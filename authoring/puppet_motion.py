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
    face = ((.50, .30, .80), (-.46, .74, .50))
    left = tuple(mix(mix(d, g, max(0, shock)), l, sag) for d, g, l in zip(DOWN, gasp, limp))
    right = tuple(mix(a, f, palm) for a, f in zip(left, face))
    shake = wave(t, .78) * smooth((t - 1.75) / .2) * smooth((2.85 - t) / .25)
    air = keys(t, (.09, 0), (.18, 1), (.30, 0, lambda u: u * u))
    return stand(hips=(0, keys(t, (0, 0), (.09, -.07), (.18, .02), (.32, -.05), (.6, -.01), (1.35, -.055), (1.6, -.045)) + .05 * air, -.03 * max(0, shock)),
                 hipr=(-4 * shock + 6 * sag, 0, 0), chest=(-13 * shock + 11 * sag, 0, 3 * shake), curl=.12 + .4 * sag,
                 head=(-9 * shock + 9 * sag + 3 * palm, 0, 13 * shake), L=left, R=right,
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


# ---------------------------------------------------------------- moving the load
OVER = ((.62, .95, .10), (.02, 1, .06))  # the load on both palms above the cap


def hoist(t):
    """Grab it low, strain, then snap it overhead and sink under it. 1.1 s, ends in totter."""
    low = keys(t, (0, 0), (.22, 1), (.50, 1.12), (.66, -.45, lambda u: u * u), (.82, .55), (1.0, .28), (1.1, .30))
    strain = wave(t, .09) * smooth((t - .2) / .1) * smooth((.54 - t) / .06)
    up = keys(t, (.48, 0), (.70, 1, back))
    reach = ((.45, -.80, .80), (.06, -.45, 1.))
    grab = keys(t, (0, 0), (.18, 1))
    arm = tuple(mix(mix(d, r, grab), o, up) for d, r, o in zip(DOWN, reach, OVER))
    toe = 26 * max(0, -low)
    return stand(hips=(.008 * strain, -.17 * low, -.06 * max(0, low) * (1 - up)), hipr=(10 * max(0, low) * (1 - up), 0, 0),
                 chest=(keys(t, (0, 0), (.24, 30), (.50, 34), (.68, -16), (.84, 4), (1.1, -4)), 2 * strain, 0),
                 head=(keys(t, (0, 0), (.24, -20), (.50, -26), (.70, 14), (.86, -12), (1.1, -8)), 3 * strain, 0), L=arm, R=arm, curl=.05,
                 footL=(.07 * grab, 0, 0, toe), footR=(.07 * grab, 0, 0, toe))


def totter(t):
    """Bandy-legged under too much weight. Loop 0.72 s."""
    s = wave(t, .72)
    lift = .075
    return stand(hips=(.062 * s, -.100 + .030 * abs(s), 0), hipr=(-2, 9 * s, 7 * s), chest=(-3, -13 * wave(t, .72, -.06), -5 * s),
                 head=(-9 + 3 * abs(s), 9 * wave(t, .72, -.13), 5 * s), L=OVER, R=OVER, curl=.0,
                 footL=(.09, lift * max(0, s) ** .8, .03 * s, 16 * max(0, s)), footR=(.09, lift * max(0, -s) ** .8, -.03 * s, 16 * max(0, -s)))


def fling(t):
    """Lean away, whip it over, teeter on one boot, then come back upright. 1.5 s."""
    wind = keys(t, (0, 0), (.20, 1), (.26, 1), (.36, 0))
    go = keys(t, (.22, 0), (.38, 1, back), (.80, .92), (1.25, 0))
    tip = wave(t, .30) * smooth((t - .42) / .08) * smooth((1.05 - t) / .3)
    behind = ((.60, .85, -.55), (.10, .95, -.35))
    ahead = ((.50, .10, 1.), (.25, .05, 1.))
    arm = tuple(mix(mix(mix(o, b, wind), f, max(0, min(1, go * 1.1))), d, keys(t, (.80, 0), (1.25, 1))) for o, b, f, d in zip(OVER, behind, ahead, DOWN))
    spin = ((.95, .30 + .5 * tip, .35), (.70, .30 + .6 * tip, .40))
    arm2 = tuple(mix(a, b, .55 * smooth((t - .42) / .08) * smooth((1.05 - t) / .3)) for a, b in zip(arm, spin))
    return stand(hips=(.03 * tip, keys(t, (0, -.09), (.20, -.20), (.34, .03), (.50, -.05), (1.25, 0)), -.10 * wind + .15 * go), hipr=(-8 * wind + 14 * go, 4 * tip, 0),
                 chest=(-22 * wind + 27 * go, 7 * tip, 0), head=(-6 * wind - 26 * go, -5 * tip, 0), L=arm2, R=arm, curl=.0,
                 footL=(.06, 0, .10 * go, 14 * go), footR=(.05, .22 * go, -.26 * go - .04 * wind, 42 * go))


def snatch(t):
    """Eyes up, arms up, on the toes; the weight lands and folds the knees. 1.2 s, ends in totter."""
    ready = keys(t, (0, 0), (.18, 1, back))
    hit = keys(t, (.42, 0), (.54, 1, lambda u: 1 - (1 - u) ** 2), (.80, .42, back), (.98, .56), (1.2, .5))
    s = wave(t, .24) * smooth((.42 - t) / .1) * smooth(t / .1)
    arm = tuple(mix(d, o, ready) for d, o in zip(DOWN, OVER))
    return stand(hips=(.03 * s, .015 * ready - .235 * hit, 0), hipr=(-3, 5 * s, 0), chest=(-9 * ready + 13 * hit, -5 * s, 0), head=(-24 * ready + 34 * hit, 5 * s, 0),
                 L=arm, R=arm, curl=.0, footL=(.04 + .10 * hit, .05 * max(0, s), 0, 20 * ready * (1 - min(1, hit))), footR=(.04 + .10 * hit, .05 * max(0, -s), 0, 20 * ready * (1 - min(1, hit))))


def dust(t):
    """Swipe, swipe, fists to the hips, chest out. 1.5 s."""
    w = wave(t, .30) * smooth(t / .08) * smooth((.66 - t) / .08)
    proud = keys(t, (.60, 0), (.72, -.12), (.94, 1, back), (1.5, .92))
    left, right = (((.52, -.42 + .22 * k * w, .84), (-.58, .34 + .5 * k * w, .84)) for k in (1, -1))
    out = min(1, max(0, proud))
    return stand(hips=(0, -.03 + .012 * abs(w) + .035 * proud, .02 * proud), hipr=(-3 * proud, 0, 0), chest=(7 - 17 * proud, 4 * w, 0), head=(9 - 17 * proud, 5 * proud, 0),
                 L=mix(left, AKIMBO, out), R=mix(right, AKIMBO, out), curl=.05 + .7 * out)


def thumb(t):
    """Wind the arm back and punch a thumbs up at whoever is watching. 1.5 s."""
    arm = keys(t, (0, 0), (.16, -.45), (.34, 1, back), (1.10, 1), (1.5, 0))
    bob = keys(t, (0, 0), (.16, -.07), (.34, .02), (.46, -.03), (.62, 0, back))
    cocked, out = ((.55, -.75, -.55), (.15, .20, .95)), ((.42, .06, .95), (.18, .72, .70))
    pose = mix(DOWN, cocked, -arm / .45) if arm < 0 else mix(DOWN if t > .5 else cocked, out, arm)
    push = max(-.45, arm)
    return stand(hips=(-.03 * push, bob, .03 * push), hipr=(0, -3 * push, -6 * push), chest=(-5 * push, -7 * push, -14 * push), head=(-3, 13 * push, 12 * push),
                 R=pose, L=mix(DOWN, AKIMBO, max(0, min(1, push))), curl=.95, footL=(.04, 0, 0, 0), footR=(.05, 0, .04, 0))


# ---------------------------------------------------------------- the crowd
UP = ((.80, .92, .02), (.48, 1, .04))
LOW = ((.62, -.80, -.32), (.42, -.75, .55))
AKIMBO = ((.95, -.85, -.10), (-.62, -.62, .42))


def lookout(t):
    """Up on the toes with a mitten over the eyes, searching the road. Loop 4 s."""
    s = wave(t, 4)
    rise = .5 + .5 * wave(t, 2, -.2)
    shade = ((.80, .42, .62), (-.72, .80, .26))
    return stand(hips=(.030 * s, -.012 + .030 * rise, .02), hipr=(3, 3 * s, 6 * s), chest=(8 + 3 * rise, -4 * s, 9 * s),
                 head=(-7 - 3 * rise, 5 * wave(t, 4, .08), 12 * wave(t, 4, -.06)), R=shade, L=AKIMBO, curl=.05,
                 footL=(.02, 0, 0, 16 * rise), footR=(.02, 0, 0, 16 * rise))


def flag(t):
    """Both arms sweep overhead, the body swings under them. Loop 1.1 s."""
    s = wave(t, 1.1)
    lag = wave(t, 1.1, -.12)
    hop = abs(wave(t, 1.1, .02))
    air = .055 * hop
    left = ((.52 - .50 * s, 1, .06), (.22 - .80 * lag, 1, .05))
    right = ((.52 + .50 * s, 1, .06), (.22 + .80 * lag, 1, .05))
    return stand(hips=(.050 * s, -.045 + air, 0), hipr=(0, 5 * s, 6 * s), chest=(-5, 11 * lag, 5 * s), head=(-8, 8 * wave(t, 1.1, -.18), 0),
                 L=left, R=right, curl=.0, handL=(0, 24 * lag, 0), handR=(0, 24 * lag, 0),
                 footL=(.05, .05 * max(0, s), 0, 14 * max(0, s)), footR=(.05, .05 * max(0, -s), 0, 14 * max(0, -s)))


def pump(t):
    """One fist drives up from the hip while the knees punch down. Loop 0.8 s."""
    y = keys(t, (0, -.10), (.14, .02), (.30, .16, lambda u: 1 - (1 - u) ** 2), (.46, .0, lambda u: u * u), (.55, -.13), (.8, -.10))
    air = max(0, y - .02)
    arm = keys(t, (0, 0), (.08, -.12), (.26, 1, back), (.46, .9), (.66, 0), (.8, 0))
    fist = tuple(mix(a, b, arm) for a, b in zip(((.55, -.75, -.45), (.05, .45, .9)), ((.42, 1, .12), (.02, 1, .10))))
    twist = -14 + 30 * arm
    toe = 30 * smooth(air / .05)
    return stand(hips=(0, y, 0), hipr=(0, 0, twist * .3), chest=(10 - 18 * arm, -7 * arm, twist), head=(-6 - 8 * arm, 5 * arm, -twist * .7),
                 R=fist, L=((.62, -.80, -.25), (-.05, -.25, .95)), curl=1., footL=(.045, air, -.03, toe), footR=(.045, air, .04, toe))


def gasp(t):
    """Mittens on the cheeks, knees knocking. Loop 0.6 s."""
    s = wave(t, .6)
    hands = ((.62, -.05, .72), (-.78, .92, .10))
    return stand(hips=(.012 * s, -.075 + .008 * wave(t, .3), -.03), hipr=(-4, 0, 2 * s), chest=(-9 + wave(t, .3), 2.5 * s, 0), head=(-7, 4 * wave(t, .6, -.1), 3 * s),
                 L=hands, R=hands, curl=.1, footL=(-.02, 0, 0, 0), footR=(-.02, 0, 0, 0))


def laugh(t):
    """Folded over, holding the belly. Loop 1.2 s."""
    shake = wave(t, .24)
    fold = .5 + .5 * wave(t, 1.2)
    belly = ((.70, -.75, .35), (-.80, -.10, .75))
    return stand(hips=(0, -.050 - .012 * shake, -.03), hipr=(4, 0, 0), chest=(4 + 24 * fold + 3 * shake, 4 * wave(t, 1.2, .2), 0),
                 head=(-22 + 26 * fold + 4 * wave(t, .24, -.2), 6 * wave(t, 1.2, .1), 0), L=belly, R=belly, curl=.4, footL=(.03, 0, 0, 0), footR=(.03, 0, 0, 0))


def shoo(t):
    """Leap back with the arms thrown wide, wobble, settle. 1.3 s."""
    y = keys(t, (0, 0), (.08, -.09), (.24, .16, lambda u: 1 - (1 - u) ** 2), (.40, -.10, lambda u: u * u), (.62, .0, back), (1.3, 0))
    air = max(0, y - .01)
    out = keys(t, (.05, 0), (.22, 1, back), (.75, .8), (1.3, 0))
    wob = wave(t, .32) * out * (t > .3)
    wide = ((1, .35 + .3 * wob, -.1), (.8, .7, .25))
    pose = tuple(mix(a, b, out) for a, b in zip(DOWN, wide))
    return stand(hips=(0, y, -.10 * out), hipr=(-6 * out, 0, 0), chest=(-16 * out, 7 * wob, 0), head=(6 * out, -6 * wob, 0), L=pose, R=pose, curl=.0,
                 footL=(.05 * out, air, -.10 * out, 0), footR=(.05 * out, air, -.02 * out, 0))


# ---------------------------------------------------------------- the courier off duty
def floss(t):
    """Arms one way, hips the other. Loop 0.9 s."""
    s = wave(t, .9)
    lag = wave(t, .9, -.05)
    front = .34 * wave(t, .9, .25)
    left = ((-.62 * lag + .25, -1, front), (-.62 * lag + .1, -1, front))
    right = ((.62 * lag + .25, -1, -front), (.62 * lag + .1, -1, -front))
    b = abs(s)
    return stand(hips=(-.085 * s, -.050 + .022 * b, 0), hipr=(0, -9 * s, 4 * s), chest=(-2, 11 * s, -5 * s), head=(-5 + 4 * b, -7 * lag, 0),
                 L=left, R=right, curl=1., footL=(.05, 0, 0, 12 * max(0, s)), footR=(.05, 0, 0, 12 * max(0, -s)))


def disco(t):
    """Point to the sky, point to the hip, step and turn the knee. Loop 1.6 s."""
    a = keys(t % 1.6, (0, 0), (.22, 1, back), (.40, 1), (.62, 0, back), (.80, 0), (1.02, 1, back), (1.20, 1), (1.42, 0, back), (1.6, 0))
    s = keys(t % 1.6, (0, 1), (.72, 1), (.90, -1), (1.52, -1), (1.6, 1))
    sky = ((.72, .95, .10), (.50, 1, .12))
    hip = ((-.10, -.85, .60), (-.55, -.80, .35))
    point = tuple(mix(p, q, a) for p, q in zip(hip, sky))
    r, l = (point, AKIMBO) if s > 0 else (AKIMBO, point)
    bob = abs(wave(t, .8))
    return stand(hips=(.055 * s * a, -.055 + .030 * bob, 0), hipr=(0, 7 * s * a, 10 * s), chest=(-4 - 5 * a, 9 * s * a, 9 * s * (a - .4)),
                 head=(-6 - 6 * a, 5 * s * a, 20 * s * (a - .3)), R=r, L=l, curl=.75,
                 footL=(.055, 0, 0, 22 * max(0, s) * bob), footR=(.055, 0, 0, 22 * max(0, -s) * bob))


def flip(t):
    """Wind up, backflip, stick it, arms out. 1.9 s."""
    y = keys(t, (0, 0), (.34, -.20), (.44, -.02), (.72, .72, lambda u: 1 - (1 - u) ** 2), (1.0, .02, lambda u: u * u), (1.12, -.19), (1.36, .02, back), (1.9, 0))
    spin = keys(t, (.42, 0), (1.0, -360, lambda u: u))
    tuck = keys(t, (.44, 0), (.62, 1), (.80, 1), (.97, 0))
    fly = .44 < t < 1.0
    swing = keys(t, (0, 0), (.32, -1), (.50, 1, back), (.62, .2), (.95, .2), (1.10, .5), (1.40, 1, back), (1.9, 1))
    rear, high, hug = ((.45, -.80, -.75), (.20, -.85, -.40)), ((.62, 1, .10), (.45, 1, .06)), ((.35, -.60, .85), (-.35, -.75, .40))
    arm = tuple(mix(d, r, -min(0, swing)) if swing < 0 else mix(d, h, swing) for d, r, h in zip(DOWN, rear, high))
    arm = tuple(mix(a, h, tuck) for a, h in zip(arm, hug))
    pose = stand(hips=(0, y, 0), hipr=(spin + (0 if fly else keys(t, (0, 0), (.32, 14), (.44, -4), (1., -4), (1.12, 12), (1.4, -3), (1.9, 0))), 0, 0),
                 chest=(keys(t, (0, 0), (.32, 22), (.46, -14), (.64, 24), (.90, 10), (1.12, 18), (1.40, -8), (1.9, -5)), 0, 0),
                 head=(keys(t, (0, 0), (.32, -16), (.5, -14), (.66, 14), (1.12, -8), (1.4, -8), (1.9, -6)), 0, 0), L=arm, R=arm, curl=.15 + .7 * tuck,
                 footL=(.035, 0, 0, 0), footR=(.035, 0, 0, 0))
    if fly:
        pose["legs"] = (-108 * tuck - 4, 112 * tuck + 8, -10 - 18 * tuck)
    return pose


def salute(t):
    """Two fingers to the peak of the cap, and a nod with it. 1.5 s."""
    up = keys(t, (0, 0), (.10, -.10), (.36, 1, back), (.74, 1), (.96, .55), (1.5, 0))
    brow = ((.92, .30, .50), (-.80, .82, .12))
    away = keys(t, (.70, 0), (.90, 1, back), (1.25, 0))
    arm = tuple(mix(mix(d, b, up), o, away) for d, b, o in zip(DOWN, brow, ((.95, .25, .62), (.45, .80, .70))))
    nod = keys(t, (.2, 0), (.46, 1), (.72, 0), (1.5, 0))
    return stand(hips=(-.015 * up, -.010 * nod, 0), hipr=(0, -2 * up, 0), chest=(-4 * up + 5 * nod, -5 * up, -4 * up), head=(-5 * up + 12 * nod, 8 * up, 0),
                 R=arm, L=mix(DOWN, AKIMBO, max(0, up)), curl=.05)


def polish(t):
    """Leaning on the bodywork, rubbing small circles. Loop 1.2 s."""
    a = math.tau * t / 1.2
    x, y = math.cos(a), math.sin(a)
    rub = ((.42 + .10 * x, -.10 + .10 * y, .92), (.02 + .28 * x, .16 + .26 * y, 1.))
    return stand(hips=(.012 * x, -.050 + .006 * y, .05), hipr=(7, 2 * x, 4 * x), chest=(14 + 2 * y, 3 * x, -7 + 3 * x), head=(-9 + 2 * math.sin(a - .6), 6 + 3 * math.cos(a - .6), 0),
                 R=rub, L=AKIMBO, curl=.0, footL=(.02, 0, .10, 0), footR=(.03, 0, -.08, 10))


def stretch(t):
    """Reach for the rafters, lean each way, shake it out. 3.4 s."""
    up = keys(t, (0, 0), (.25, -.08), (.95, 1), (2.3, 1), (2.75, 0), (3.4, 0))
    lean = keys(t, (.9, 0), (1.35, 1), (1.6, 1), (2.05, -1), (2.3, -1), (2.7, 0))
    shake = wave(t, .16) * smooth((t - 2.65) / .1) * smooth((3.3 - t) / .3)
    high = ((.30, 1, .02), (-.18, 1, -.04))
    pose = tuple(mix(a, b, up) for a, b in zip(DOWN, high))
    toes = 20 * max(0, up) * (1 - abs(lean))
    return stand(hips=(.045 * lean, -.02 + .035 * max(0, up) * (1 - abs(lean)), 0), hipr=(0, 5 * lean, 0), chest=(-9 * up, 15 * lean + 4 * shake, 5 * shake),
                 head=(-14 * up, 9 * lean + 5 * shake, 0), L=pose, R=pose, curl=.7 * max(0, up), footL=(.03, 0, 0, toes), footR=(.03, 0, 0, toes))


def tap(t):
    """Hands on hips, one boot tapping, a look down the road. Loop 2.4 s."""
    beat = abs(wave(t, .8)) ** .7
    s = wave(t, 2.4)
    return stand(hips=(-.045, -.012, 0), hipr=(0, -4, 0), chest=(-2, 5 + 1.5 * s, 4 * s), head=(-3 + 2 * beat, 5 * wave(t, 2.4, .1), 11 * wave(t, 2.4, -.1)),
                 L=AKIMBO, R=AKIMBO, curl=.5, footR=(.05, 0, .06, -20 * beat))


# ---------------------------------------------------------------- the courier in trouble
def rage(t):
    """Stamp, stamp, stamp, throw the arms down, then puff. 3.0 s."""
    live = smooth(t / .2) * smooth((2.0 - t) / .3)
    s = wave(t, .44)
    down = keys(t, (1.75, 0), (2.0, 1, back), (3.0, 1))
    lift = .15
    fists = ((.75, .10 + .75 * s, .45), (.05, .95 + .3 * s, .45))
    wild = ((.75, .10 - .75 * s, .45), (.05, .95 - .3 * s, .45))
    puff = wave(t, .8) * down
    left, right = (tuple(mix(mix(d, f, live), w, down) for d, f, w in zip(DOWN, fs, ((.55, -1, -.25), (.20, -1, .10)))) for fs in (fists, wild))
    return stand(hips=(.040 * s * live, -.060 + .02 * abs(s) * live + .008 * puff, 0), hipr=(5, 7 * s * live, 0), chest=(12 * live + 9 * down + 2.5 * puff, -7 * s * live, 0),
                 head=(-3 * live + 7 * down - 2 * puff, 7 * wave(t, .44, -.1) * live, 14 * wave(t, .44) * live), L=left, R=right, curl=1.,
                 footL=(.03, lift * max(0, s) * live, .02, -8 * max(0, s) * live), footR=(.03, lift * max(0, -s) * live, .02, -8 * max(0, -s) * live))


def kneel(t):
    """Knees give way, both arms to the heavens, then the head goes down. 3.2 s."""
    fall = keys(t, (.10, 0), (.50, 1, lambda u: u * u), (.60, .94), (.72, 1), (3.2, 1))
    plead = keys(t, (.45, 0), (.95, 1, back), (1.75, 1), (2.35, 0))
    slump = keys(t, (1.75, 0), (2.45, 1), (3.2, 1))
    shake = wave(t, .30) * plead
    sky = ((.62, .85, .42), (.35, 1, .30 + .15 * shake))
    limp = ((.18, -1, .30), (.04, -.92, .52))
    pose = tuple(mix(mix(d, s, max(0, plead)), l, slump) for d, s, l in zip(DOWN, sky, limp))
    out = stand(hips=(0, -.27 * fall, .02 * fall), hipr=(4 * fall, 0, 0), chest=(-15 * plead + 27 * slump + 2 * shake, 0, 0), head=(-19 * plead + 20 * slump, 3 * shake, 0),
                L=pose, R=pose, curl=.1 + .4 * slump)
    if t > .10:
        out["legs"] = (mix(0, -10, fall), mix(0, 98, fall), mix(0, 36, fall))
    return out


CLIPS = {  # name: (function, seconds, loops)
    "idle": (idle, 4., True), "walk": (walk, 1., True), "carry": (carry, 1., True), "hold": (hold, 3., True),
    "heave": (heave, .9, False), "set_down": (set_down, 1.4, False), "wave": (hail, 2.1, False), "worry": (worry, .9, True),
    "drop": (drop, 2.9, False), "cheer": (cheer, 1.2, True), "clap": (clap, .8, True), "sway": (sway, 2.4, True),
    "cling": (cling, .7, True), "drive": (drive, 3., True),
    "lookout": (lookout, 4., True), "flag": (flag, 1.1, True), "pump": (pump, .8, True), "gasp": (gasp, .6, True),
    "laugh": (laugh, 1.2, True), "shoo": (shoo, 1.3, False), "floss": (floss, .9, True), "disco": (disco, 1.6, True),
    "flip": (flip, 1.9, False), "salute": (salute, 1.5, False), "polish": (polish, 1.2, True), "stretch": (stretch, 3.4, False),
    "hoist": (hoist, 1.1, False), "totter": (totter, .72, True), "fling": (fling, 1.5, False), "snatch": (snatch, 1.2, False),
    "dust": (dust, 1.5, False), "thumb": (thumb, 1.5, False),
    "tap": (tap, 2.4, True), "rage": (rage, 3., False), "kneel": (kneel, 3.2, False),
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
        if "legs" in pose:  # in the air or on the knees: angles, not ground contact
            for part, angle in zip(("Thigh", "Shin", "Foot"), pose["legs"]):
                q[part + tag] = turn((angle, 0, 0))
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
