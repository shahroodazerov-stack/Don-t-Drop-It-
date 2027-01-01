"""Small mechanical replies, in mono so the driver hears which side answered."""

from audiofx import cut, ends, export, fit, layer


def effect(name, *events):
    clips = []
    for start, source, begin, end, rate, gain in events:
        clip = cut(source, begin, end, rate=abs(rate), back=rate < 0)
        clips.append((start, fit(ends(clip, 0.004, 0.078), -24, 110, 13400), gain))
    export("world", name, fit(ends(layer(*clips), 0.003, 0.064), -20.4, 89, 14600))


# A swinging porcelain cup rocks against its stop. The passengers take over.
effect(
    "teacup",
    (0, "wood", 0.778, 0.984, 0.84, -3),
    (0.078, "pans", 2.099, 2.46, 1.81, -7),
    (0.139, "cheer", 0.21, 1.838, 1.33, -3),
    (0.206, "service", 0.174, 1.233, 1.77, -8),
)

# Hinges open against a spring. The end stop cuts the bird off.
effect(
    "cuckoo",
    (0, "lock", 0.071, 0.572, 1.53, -6),
    (0.095, "woodgate", 1.041, 1.813, 1.64, -9),
    (0.171, "birdsong", 0.249, 0.689, 0.79, 0),
    (0.58, "birdsong", 0.253, 0.718, 0.62, -2),
    (1.05, "wood", 2.316, 2.505, 0.78, -6),
)

# Two snaps of canvas and a laugh from a large seabird.
effect(
    "skipper",
    (0, "paper", 1.174, 1.696, 1.84, -7),
    (0.06, "gull", 0.034, 1.54, 1.24, -2),
    (0.364, "paper", 0.024, 0.601, 1.29, -8),
    (0.617, "wood", 0.778, 0.96, 1.62, -5),
    (0.80, "wood", 0.781, 0.986, 1.79, -6),
)

# A magician's top hat. Pre-echo the poof, then let the rabbit land.
effect(
    "hatbox",
    (0, "confetti", 0.055, 0.571, -1.96, -5),
    (0.184, "coil", 0.044, 1.157, 1.51, -2),
    (0.207, "confetti", 0.024, 1.07, 1.41, -5),
    (0.662, "stamp", 0.35, 0.64, 0.81, -3),
    (0.749, "wood", 2.299, 2.512, 1.31, -9),
)

# One loose rim buzzes when the two sticks come down together.
effect(
    "barrel",
    (0, "pans", 2.096, 2.717, 0.57, 0),
    (0.021, "wood", 0.784, 1.064, 0.6, -1),
    (0.07, "rattle", 0.408, 1.23, 1.09, -7),
    (0.373, "pans", 2.11, 2.579, 1.52, -5),
    (0.575, "chirp", 0.461, 0.874, 1.47, -6),
)

# The film runs away with the projector and the reel slaps the spindle.
effect(
    "reel",
    (0, "clicks", 0.293, 1.129, 1.17, -4),
    (0.062, "socket", 2.19, 3.392, 1.74, -4),
    (0.308, "zip", 0.218, 0.676, 0.745, -3),
    (0.706, "clicks", 0.34, 1.102, 2.03, -7),
    (0.863, "paper", 1.17, 1.702, 1.731, -3),
)

# A tabletop launch. The pump wheezes to a stop before the latch falls.
effect(
    "planetarium",
    (0, "lock", 0.074, 0.601, 0.89, -3),
    (0.086, "pump", 0.284, 1.593, 1.18, -6),
    (0.172, "lift_off", 0.384, 2.68, 1.93, -1),
    (1.053, "stamp", 0.364, 0.658, 0.879, -7),
)
