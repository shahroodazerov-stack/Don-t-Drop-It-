"""Hand-timed clips for the job 1 cast. Every clip is a function of seconds.

Directions are (side, up, forward). side is outward from the body for a limb and
toward the character's +X otherwise. Feet are solved to the ground, so a planted
foot never slides, and the scarf and cap follow with a spring.
"""
import math

import bpy
from mathutils import Matrix, Quaternion, Vector

FPS = 30
HIP = .60
DOWN = ((.30, -1, .02), (.22, -1, .22))  # relaxed arm: upper, fore


def smooth(u):
    u = max(0, min(1, u))
    return u * u * (3 - 2 * u)


def back(u, k=1.6):
    """Ease out with overshoot."""
    u = max(0, min(1, u)) - 1
    return 1 + u * u * ((k + 1) * u + k)


def mix(a, b, u):
    if isinstance(a, (tuple, list)):
        return tuple(mix(x, y, u) for x, y in zip(a, b))
    return a + (b - a) * u


def keys(t, *marks):
    """marks: (time, value[, ease]). ease shapes the arrival at that mark."""
    if t <= marks[0][0]:
        return marks[0][1]
    for a, b in zip(marks, marks[1:]):
        if t <= b[0]:
            ease = b[2] if len(b) > 2 else smooth
            return mix(a[1], b[1], ease((t - a[0]) / (b[0] - a[0])))
    return marks[-1][1]


def wave(t, period, phase=0.):
    return math.sin(math.tau * (t / period + phase))


def stand(**k):
    pose = {"hips": (0, 0, 0), "hipr": (0, 0, 0), "chest": (0, 0, 0), "head": (0, 0, 0),
            "L": DOWN, "R": DOWN, "curl": .25, "footL": (0, 0, 0, 0), "footR": (0, 0, 0, 0)}
    pose.update(k)
    return pose


# rotations are degrees: (forward pitch, roll to +X, yaw to +X)
def idle(t):
    b = wave(t, 2)
    shift = wave(t, 4)
    return stand(hips=(.022 * shift, -.006 + .005 * b, 0), hipr=(0, 1.8 * shift, 0),
                 chest=(1.5 + 1.6 * b, -2.6 * shift, 2 * wave(t, 4, .1)),
                 head=(-1.5 - 1.3 * wave(t, 2, -.08), 3.2 * wave(t, 4, .12), 7 * wave(t, 4, -.18)),
                 L=((.34 + .03 * b, -1, .03), (.26, -1, .24 + .03 * b)), R=((.34 + .03 * b, -1, .03), (.26, -1, .24 + .03 * b)))


STRIDE = .84  # metres per cycle, read by the game to match ground speed


def gait(t, period=1., reach=STRIDE / 4, lift=.13):
    """Contact, down, pass, up. The planted foot moves back at a constant speed."""
    feet = []
    for phase in (0., .5):
        u = (t / period + phase) % 1
        if u < .5:
            fwd, up, pitch = reach * (1 - 4 * u), 0, keys(u, (0, -22), (.08, 0), (.36, 0), (.5, 32))
        else:
            v = (u - .5) * 2
            fwd = reach * (-1 + 2 * smooth(v))
            up, pitch = lift * math.sin(math.pi * v) ** 1.2, keys(v, (0, 32), (.35, 38), (.8, -20), (1, -22))
        feet.append((0, up, fwd, pitch))
    return feet


def walk(t):
    left, right = gait(t)
    swing = math.cos(math.tau * t)
    bob = math.cos(math.tau * 2 * (t - .10))
    return stand(footL=left, footR=right, hips=(.024 * math.sin(math.tau * (t + .0)) * -1, -.030 - .024 * bob, 0),
                 hipr=(4, 3.5 * math.sin(math.tau * t), 9 * swing), chest=(3 + 1.5 * bob, -4 * math.sin(math.tau * t), -17 * swing),
                 head=(-4 - 2 * math.cos(math.tau * 2 * (t - .2)), 3 * math.sin(math.tau * (t - .06)), 7 * swing),
                 L=((.42, -1, -.62 * swing), (.34, -1, .30 - .75 * math.cos(math.tau * (t - .06)))),
                 R=((.42, -1, .62 * swing), (.34, -1, .30 + .75 * math.cos(math.tau * (t - .06)))), curl=.45)


HOLD = ((.50, -.55, .72), (.10, .18, 1.))


def carry(t):
    left, right = gait(t, 1., STRIDE / 4 * .72, .085)
    swing = math.cos(math.tau * t)
    bob = math.cos(math.tau * 2 * (t - .10))
    return stand(footL=left, footR=right, hips=(-.034 * math.sin(math.tau * t), -.052 - .020 * bob, .015),
                 hipr=(-4, 4.5 * math.sin(math.tau * t), 5 * swing), chest=(-10 + bob, -5 * math.sin(math.tau * t), -4 * swing),
                 head=(7, 4 * math.sin(math.tau * (t - .07)), 5 * math.sin(math.tau * t)), L=HOLD, R=HOLD, curl=.1)


def hold(t):
    b = wave(t, 1.5)
    return stand(hips=(.012 * wave(t, 3), -.045 + .006 * b, .01), hipr=(-3, 1.5 * wave(t, 3), 0), chest=(-9 + 1.2 * b, -2 * wave(t, 3), 0),
                 head=(6, 3 * wave(t, 3, .1), 6 * wave(t, 3, -.2)), L=HOLD, R=HOLD, curl=.1,
                 footL=(.035, 0, 0, 0), footR=(.035, 0, .0, 0))


def heave(t):
    """Crouch, breathe in, lift with the legs. 0.9 s, ends in hold."""
    low = keys(t, (0, 0), (.30, 1), (.42, 1.06), (.72, -.14, smooth), (.9, 0))
    lean = keys(t, (0, 0), (.30, 26), (.42, 30), (.70, -14), (.9, -9))
    arms = keys(t, (0, 0), (.28, 1))
    reach = ((.45, -.85, .75), (.06, -.45, 1.))
    up = keys(t, (.40, 0), (.74, 1, back))
    pose = tuple(mix(mix(d, r, arms), h, up) for d, r, h in zip(DOWN, reach, HOLD))
    return stand(hips=(0, -.045 * up - .14 * low, -.05 * low), hipr=(lean * .4, 0, 0), chest=(lean, 0, 0),
                 head=(keys(t, (0, 0), (.3, -14), (.42, -18), (.7, 12), (.9, 6)), 0, 0), L=pose, R=pose, curl=.1,
                 footL=(.035, 0, 0, 0), footR=(.035, 0, 0, 0))


def set_down(t):
    """Lower the load, let go, then a small proud bounce with hands on hips. 1.4 s."""
    down = keys(t, (0, 0), (.32, 1), (.50, 1), (.80, -.10), (1.0, 0))
    out = keys(t, (.42, 0), (.72, 1, back))
    reach = ((.45, -.80, .80), (.06, -.35, 1.))
    akimbo = ((.95, -.85, -.10), (-.62, -.62, .42))
    pose = tuple(mix(mix(h, r, max(0, min(1, down))), a, out) for h, r, a in zip(HOLD, reach, akimbo))
    return stand(hips=(0, -.045 * (1 - out) - .10 * down, -.03 * down), chest=(mix(-9, -5, out) + 24 * down, 0, 0),
                 head=(mix(6, -5, out) - 8 * down, keys(t, (.7, 0), (.95, 7), (1.4, 5)), 0), L=pose, R=pose, curl=.5)


def hail(t):
    """Wave: the elbow leads, the wrist trails."""
    up = keys(t, (0, 0), (.10, -.12), (.40, 1, back), (1.75, 1), (2.1, 0))
    w = wave(t, .52) * smooth((t - .3) / .2) * smooth((1.8 - t) / .25)
    lag = wave(t, .52, -.14) * smooth((t - .3) / .2) * smooth((1.8 - t) / .25)
    raised = ((1., .34, .02), (.42 + .42 * w, 1, .06))
    arm = tuple(mix(d, r, up) for d, r in zip(DOWN, raised))
    return stand(hips=(-.02 * up, .012 * max(0, up) * abs(wave(t, .52)), 0), hipr=(0, -2 * up, 0), chest=(-3 * up, -7 * up + 1.5 * lag, -5 * up),
                 head=(-4 * up, 9 * up - 2 * lag, 0), R=arm, L=((.40, -1, .0), (.30, -1, .3)), curl=.0, handR=(0, 26 * lag, 0))


def worry(t):
    """Hopping from foot to foot, mittens pulling the cap down. Loop 0.9 s."""
    s = math.sin(math.tau * t / .9)
    hop = abs(s)
    hands = ((.90, .62, .16), (-.30, 1, -.02))
    return stand(hips=(.045 * s, -.050 + .034 * hop, 0), hipr=(3, 6 * s, 5 * s), chest=(9 - 3 * hop, -8 * s, -5 * s),
                 head=(4 + 3 * hop, 6 * math.sin(math.tau * (t / .9 - .08)), -7 * s), L=hands, R=hands, curl=.55,
                 footL=(.02, .085 * max(0, s) ** 1.2, .0, 18 * max(0, s)), footR=(.02, .085 * max(0, -s) ** 1.2, 0, 18 * max(0, -s)))


def drop(t):
    """Gasp and recoil, freeze, sag, facepalm, slow head shake. 2.9 s."""
    shock = keys(t, (0, 0), (.09, -.25), (.26, 1, back), (.78, .92), (1.15, 0))
    sag = keys(t, (.80, 0), (1.35, 1.08), (1.6, 1))
    palm = keys(t, (1.30, 0), (1.62, 1, back), (2.9, 1))
    gasp = ((.92, -.10, .55), (-.30, .95, .34))
    limp = ((.24, -1, .16), (.10, -1, .28))
    face = ((.62, -.06, .86), (-.60, .80, .02))
    left = tuple(mix(mix(d, g, max(0, shock)), l, sag) for d, g, l in zip(DOWN, gasp, limp))
    right = tuple(mix(a, f, palm) for a, f in zip(left, face))
    shake = wave(t, .78) * smooth((t - 1.75) / .2) * smooth((2.85 - t) / .25)
    air = keys(t, (.09, 0), (.18, 1), (.30, 0, lambda u: u * u))
    return stand(hips=(0, keys(t, (0, 0), (.09, -.07), (.18, .02), (.32, -.05), (.6, -.01), (1.35, -.055), (1.6, -.045)) + .05 * air, -.03 * max(0, shock)),
                 hipr=(-4 * shock + 6 * sag, 0, 0), chest=(-13 * shock + 17 * sag, 0, 3 * shake), curl=.12 + .4 * sag,
                 head=(-9 * shock + 19 * sag + 6 * palm, 0, 13 * shake), L=left, R=right,
                 footL=(.03 * max(0, shock), .06 * air, 0, 14 * air), footR=(.03 * max(0, shock), .06 * air, 0, 14 * air))


def cheer(t):
    """Crouch, leap with both arms up, land soft, bounce. Loop 1.2 s."""
    y = keys(t, (0, -.03), (.20, -.125), (.31, .03), (.50, .27, lambda u: 1 - (1 - u) ** 2), (.70, .02, lambda u: u * u), (.80, -.13), (.99, .0, back), (1.2, -.03))
    air = max(0, y - .02)
    arms = keys(t, (0, .62), (.20, -.05), (.40, 1.0, back), (.72, .95), (.86, .45), (1.02, .72, back), (1.2, .62))
    low = ((.62, -.80, -.32), (.42, -.75, .55))
    high = ((.80, .92, .02), (.48, 1, .04))
    pose = tuple(mix(a, b, arms) for a, b in zip(low, high))
    tuck = smooth(air / .2)
    toe = 34 * smooth(air / .06)
    return stand(hips=(0, y, 0), chest=(keys(t, (0, -3), (.2, 17), (.42, -10), (.78, 10), (1.0, -5), (1.2, -3)), 0, 0),
                 head=(keys(t, (0, -7), (.2, 4), (.42, -15), (.8, 5), (1.0, -9), (1.2, -7)), 0, 0), L=pose, R=pose, curl=.15 + .5 * arms,
                 footL=(.035, air * .98, -.09 * tuck, toe), footR=(.035, air * .98 + .05 * tuck, .05 * tuck, toe * .8))


def clap(t):
    """Two claps and a knee bounce. Loop 0.8 s."""
    c = .5 + .5 * math.cos(math.tau * t / .4)
    open_, shut = ((.72, -.34, .70), (.10, .42, .90)), ((.52, -.40, .86), (-.62, .42, .80))
    pose = tuple(mix(a, b, c ** 1.5) for a, b in zip(open_, shut))
    b = abs(wave(t, .8))
    return stand(hips=(.018 * wave(t, .8), -.022 + .018 * b, 0), hipr=(0, 2.5 * wave(t, .8), 0), chest=(2 - 2 * b, -4 * wave(t, .8), 0),
                 head=(-5 + 3 * b, 6 * wave(t, .8, -.08), 0), L=pose, R=pose, curl=.0)


def sway(t):
    """The couple's slow dance: weight from foot to foot. Loop 2.4 s."""
    s = wave(t, 2.4)
    c = wave(t, 2.4, -.10)
    inner, outer = ((.75, -.30, .55), (.45, .10, .90)), ((.46, -.95, .05), (.30, -.80, .55))
    return stand(hips=(.052 * s, -.020 + .014 * abs(s), 0), hipr=(0, 5 * s, 4 * s), chest=(-2, -7 * c, 3 * s), head=(-3, 8 * wave(t, 2.4, -.16), 4 * s),
                 L=tuple(mix(a, b, .1 + .06 * c) for a, b in zip(outer, inner)), R=tuple(mix(a, b, .1 - .06 * c) for a, b in zip(outer, inner)), curl=.3,
                 footL=(.01, .022 * max(0, s), 0, 9 * max(0, s)), footR=(.01, .022 * max(0, -s), 0, 9 * max(0, -s)))


def cling(t):
    """Toppers in trouble: arms windmilling, body fighting the lean. Loop 0.7 s."""
    a = math.tau * t / .7
    left = ((.95, .30 + .55 * math.sin(a), .45 * math.cos(a)), (.75, .55 + .5 * math.sin(a - .5), .55 * math.cos(a - .5)))
    right = ((.95, .30 + .55 * math.sin(a + math.pi), .45 * math.cos(a + math.pi)), (.75, .55 + .5 * math.sin(a + math.pi - .5), .55 * math.cos(a + math.pi - .5)))
    s = math.sin(a)
    return stand(hips=(.022 * s, -.055 + .012 * math.cos(2 * a), 0), hipr=(-3, 5 * s, 0), chest=(-5, -9 * s, 6 * s), head=(-5, 9 * math.sin(a - .4), 0),
                 L=left, R=right, curl=.0, footL=(.05, 0, .0, 0), footR=(.05, 0, 0, 0))


def drive(t):
    """Seated. The game puts the mittens on the wheel. Loop 3 s."""
    b = wave(t, 1.5)
    arm = ((.45, -.75, .55), (-.15, .1, 1.))
    return stand(seated=1, chest=(2 + .9 * b, 1.2 * wave(t, 3), 0), head=(-2 - .8 * b, 1.5 * wave(t, 3, .1), 0), L=arm, R=arm, curl=.7)


CLIPS = {  # name: (function, seconds, loops)
    "idle": (idle, 4., True), "walk": (walk, 1., True), "carry": (carry, 1., True), "hold": (hold, 3., True),
    "heave": (heave, .9, False), "set_down": (set_down, 1.4, False), "wave": (hail, 2.1, False), "worry": (worry, .9, True),
    "drop": (drop, 2.9, False), "cheer": (cheer, 1.2, True), "clap": (clap, .8, True), "sway": (sway, 2.4, True),
    "cling": (cling, .7, True), "drive": (drive, 3., True),
}


def turn(deg):
    p, r, y = (math.radians(d) for d in deg)
    return (Matrix.Rotation(y, 3, "Z") @ Matrix.Rotation(r, 3, "Y") @ Matrix.Rotation(p, 3, "X")).to_quaternion()


def limb(rest, d, s):
    """Shortest turn from the rest direction to d = (outward, up, forward)."""
    return rest.rotation_difference(Vector((d[0] * s, -d[2], d[1])).normalized())


def solve(bones, pose):
    """Return {bone: rotation in body axes relative to its parent}, plus the hip offset."""
    q = {}
    side, up, fwd = pose["hips"]
    q["Hips"] = turn(pose["hipr"])
    q["Chest"] = turn(pose["chest"])
    q["Head"] = turn(pose["head"])
    hip_offset = Vector((side, -fwd, up))
    for tag, s in (("_L", -1), ("_R", 1)):
        a, b = pose[tag[1]]
        rest_u = (bones["Shoulder" + tag].tail_local - bones["Shoulder" + tag].head_local).normalized()
        rest_f = (bones["Elbow" + tag].tail_local - bones["Elbow" + tag].head_local).normalized()
        qa = limb(rest_u, a, s)
        # The forearm keeps the upper arm's twist, then takes the shortest turn.
        qb = (qa @ rest_f).rotation_difference(Vector((b[0] * s, -b[2], b[1])).normalized()) @ qa
        q["Shoulder" + tag] = qa
        q["Elbow" + tag] = qa.inverted() @ qb
        hand = pose.get("hand" + tag[1])
        axis = qb.inverted()
        q["Hand" + tag] = axis @ turn(hand) @ qb if hand else Quaternion()
        d = (bones["Hand" + tag].tail_local - bones["Hand" + tag].head_local).normalized()
        q["Fingers" + tag] = Quaternion(d.cross(Vector((0, -1, 0))).normalized(), math.radians(62) * pose["curl"])
        # Leg: two-bone solve in body space, then undo the hips.
        h0, k0, a0 = (bones[n + tag].head_local.copy() for n in ("Thigh", "Shin", "Foot"))
        if pose.get("seated"):
            q["Thigh" + tag] = turn((-84, 0, s * 6))
            q["Shin" + tag] = turn((58, 0, 0))
            q["Foot" + tag] = turn((18, 0, 0))
            continue
        hip = bones["Hips"].head_local
        root = hip + hip_offset + q["Hips"] @ (h0 - hip)
        f = pose["foot" + tag[1]]
        ankle = a0 + Vector((f[0] * s, -f[2], f[1]))
        pitch = math.radians(f[3])
        # Rolling the boot lifts the ankle about the toe or the heel.
        pivot = Vector((0, -.13 if pitch > 0 else .06, -a0.z))
        ankle += pivot - Matrix.Rotation(pitch, 3, "X") @ pivot
        l1, l2 = (k0 - h0).length, (a0 - k0).length
        to = ankle - root
        dist = min(to.length, (l1 + l2) * .9995)
        u = to.normalized()
        x = (l1 * l1 - l2 * l2 + dist * dist) / (2 * dist)
        pole = Vector((s * .22, -1, 0))
        pole = (pole - u * pole.dot(u)).normalized()
        knee = root + u * x + pole * math.sqrt(max(0, l1 * l1 - x * x))
        end = root + u * dist
        thigh = (k0 - h0).normalized().rotation_difference((knee - root).normalized())
        shin = (thigh @ (a0 - k0).normalized()).rotation_difference((end - knee).normalized()) @ thigh
        foot = Matrix.Rotation(pitch, 3, "X").to_quaternion()
        q["Thigh" + tag] = q["Hips"].inverted() @ thigh
        q["Shin" + tag] = thigh.inverted() @ shin
        q["Foot" + tag] = shin.inverted() @ foot
    return q, hip_offset


def follow(frames, loop):
    """Scarf, cap and satchel trail the body on damped springs."""
    n = len(frames)
    state = {"Scarf1": [0, 0, 0, 0], "Scarf2": [0, 0, 0, 0], "Cap": [0, 0, 0, 0], "Satchel": [0, 0, 0, 0]}
    tune = {"Scarf1": (150, 9, 1.), "Scarf2": (90, 6.5, 1.35), "Cap": (330, 13, .55), "Satchel": (190, 10, .7)}

    def drive_at(i):
        def at(j):
            q, off = frames[j % n if loop else max(0, min(n - 1, j))]
            tilt = (q["Hips"] @ q["Chest"]).to_euler()
            return off, tilt
        (a, _), (b, e), (c, _) = at(i - 1), at(i), at(i + 1)
        acc = (c - 2 * b + a) * FPS * FPS
        return e, acc
    out = [None] * n
    for i in range((3 if loop else 1) * n):
        e, acc = drive_at(i)
        for name, st in state.items():
            k, c, gain = tune[name]
            # cloth wants to hang straight down whatever the torso does, and kicks up on landings
            goal_p = -e.x * .75 * gain + max(-.6, min(.6, acc.z * .030)) * gain * (1 if name != "Cap" else .5)
            goal_r = -e.y * .85 * gain - max(-.4, min(.4, acc.x * .030)) * gain
            for g, p, v in ((goal_p, 0, 1), (goal_r, 2, 3)):
                for _ in range(4):
                    dt = 1 / FPS / 4
                    st[v] += ((g - st[p]) * k - st[v] * c) * dt
                    st[p] += st[v] * dt
        out[i % n] = {name: (max(-.9, min(.35, st[0])), st[2]) for name, st in state.items()}
    return out


def animate(rig):
    bones = rig.data.bones
    rig.animation_data_create()
    for pb in rig.pose.bones:
        pb.rotation_mode = "QUATERNION"
    for name, (fn, seconds, loop) in CLIPS.items():
        count = round(seconds * FPS)
        frames = [solve(bones, fn(i / FPS)) for i in range(count + (not loop))]
        cloth = follow(frames, loop)
        if loop:
            frames.append(frames[0])
            cloth.append(cloth[0])
        action = bpy.data.actions.new(name)
        action.use_fake_user = True
        rig.animation_data.action = action
        last = {}
        for i, (q, off) in enumerate(frames):
            for part, (p, r) in cloth[i].items():
                q[part] = (Matrix.Rotation(r, 3, "Y") @ Matrix.Rotation(p, 3, "X")).to_quaternion()
            for pb in rig.pose.bones:
                rest = pb.bone.matrix_local.to_quaternion()
                now = rest.inverted() @ q.get(pb.name, Quaternion()) @ rest
                if pb.name in last and now.dot(last[pb.name]) < 0:
                    now.negate()
                last[pb.name] = now
                pb.rotation_quaternion = now
                pb.keyframe_insert("rotation_quaternion", frame=i, group=pb.name)
            hip = rig.pose.bones["Hips"]
            hip.location = hip.bone.matrix_local.to_quaternion().inverted() @ off
            hip.keyframe_insert("location", frame=i, group="Hips")
        for curve in action.fcurves:
            for k in curve.keyframe_points:
                k.interpolation = "LINEAR"
    rig.animation_data.action = bpy.data.actions["idle"]
