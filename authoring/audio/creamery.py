"""Three calls for the dairy. Give each collar a different little bell."""

import numpy as np
from scipy.interpolate import PchipInterpolator
from scipy.signal import butter, sosfilt

from audiofx import cut, ends, export, fit, layer, sr


# Crank the lamb call up to a mew. Slow down at the end as the mouth shuts.
def cat(a, b, rate):
    base = cut("sheep", a, b)[:, 0]
    x = np.arange(len(base))
    fly = PchipInterpolator(np.linspace(0, 1, len(rate)), rate)(x / len(base)).cumsum()
    at = fly[fly < len(base)]
    v = np.interp(at, x, base)
    v = sosfilt(butter(2, 5094, fs=sr, output="sos"), v)
    return fit(ends(v[:, None], 0.038, 0.09), -20.3, 371, 7170)


calls = [
    ("pip", cat(3.16, 4.16, [1.63, 2.44, 1.58, 1.26, 1.41])),
    ("dot", cat(3.21, 3.99, [1.61, 2.58, 2.32, 1.39, 1.121])),
    ("mittens", cat(3.15, 4.2, [1.664, 2.02, 1.499, 1.339, 1.083])),
]
for (name, mew), speed in zip(calls, (2.13, 2.56, 1.93)):
    chime = cut("chimes", 0.206, 0.942, rate=speed)
    bell = fit(ends(chime, 0.005, 0.191), -23, 1650, 11602)
    export("world", name, layer((0, mew, 0), (0.296, bell, -9)))

# The garage cat purrs like the pickup. Flutter the idle with the snore.
growl = fit(ends(cut("snore", 0.5, 2.04, rate=1.17), 0.133, 0.22), -22, 72, 1400)
motor = fit(ends(cut("petrol_idle", 1.72, 3.489, rate=1.78), 0.18, 0.295), -22, 112, 1330)
purr = fit(layer((0.0, growl, -1), (0.12, motor, -4)), -21, 55, 2100)
t = np.arange(len(purr)) / sr
swing = (1.0 + np.sin((t * 23.318 + 0.041 * np.sin(t * 28.1)) * np.pi * 2.0)) * 0.5
purr *= 0.137 + 0.863 * swing[:, None] ** 1.91
export("world", "purr", layer((0.173, purr, 0)))
