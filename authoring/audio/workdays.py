"""Location sound cut to the moving sets. Time zero is the moving part's cue.

Use the field recordings and the prop table, even for the lunar pieces. Keep
the middle clear for the motor and the important, dry sounds from the load.
"""

from audiofx import cut, ends, export, fit, layer


def spot(name, *parts):
    shots = []
    for offset, source, a, b, rate, level in parts:
        clip = cut(source, a, b, rate=abs(rate), back=rate < 0.0)
        x = fit(ends(clip, 0.003, 0.093), -24, 145, 11700)
        shots.append((offset, x, level))
    mix = fit(ends(layer(*shots), 0.002, 0.069), -21.3, 125, 12900)
    export("world", name, mix)


# A nail against an open beam with another hit one floor below.
spot("joinery",
     (0.000, "wood", 0.781, 1.051, 1.092, 0),
     (0.016, "pans", 2.097, 2.404, 1.514, -11),
     (0.259, "wood", 2.323, 2.575, 0.735, -7))

# The crank makes a half turn before the cutout drops onto the roller.
spot("heartwood",
     (0.000, "woodfall", 0.324, 0.696, 0.942, -2),
     (0.011, "wood", 2.325, 2.603, 0.617, 0),
     (0.090, "pump", 1.378, 2.132, 1.453, -5),
     (0.558, "wood", 0.777, 0.973, 1.42, -3),
     (0.677, "wood", 2.314, 2.502, 1.6, -6))

# Each mallet takes one swing. Match the separation in fair_day.gd.
spot("twin_mallets",
     (0.000, "wood", 0.781, 0.994, 0.619, 0),
     (0.016, "pans", 2.097, 2.402, 0.736, -6),
     (0.441, "wood", 2.331, 2.587, 0.702, -2),
     (0.449, "rattle", 0.477, 0.889, 1.297, -7))

# An enamel cup rolling round a steel sink.
spot("mess_tin",
     (0.000, "pans", 2.821, 3.303, 1.079, -1),
     (0.210, "water", 1.198, 2.416, 1.62, -8),
     (0.351, "pans", 2.095, 2.643, 1.31, -5),
     (0.567, "service", 0.172, 0.822, 1.19, -9))

spot("capstan",
     (0.000, "socket", 2.205, 3.322, 0.957, 0),
     (0.017, "liftcable", 0.71, 2.16, 1.299, -6),
     (0.832, "lock", 0.218, 0.571, 1.255, -3))

# High drops to go over a low belly flop.
spot("belly_flop",
     (0.000, "puddle", 0.263, 1.182, 0.873, 0),
     (0.004, "woodfall", 0.306, 0.691, 0.702, -7),
     (0.139, "water", 0.061, 1.378, 1.789, -3),
     (0.212, "bubbles", 0.242, 1.195, 1.284, -9))

# The same lump of rubber chirps from the rushes and creaks in the swing.
spot("lily_pad",
     (0.000, "rubber", 0.147, 0.454, 0.617, -1),
     (0.103, "wobble", 0.082, 0.603, 0.959, -8),
     (0.522, "rubber", 0.144, 0.509, 0.786, -2),
     (0.861, "drop", 0.259, 0.573, 1.53, -8))
spot("seesaw",
     (0.000, "wood", 2.317, 2.624, 0.804, -3),
     (0.098, "woodgate", 1.04, 1.674, 1.563, -3),
     (0.182, "rubber", 0.157, 0.79, 1.427, -6))

# A landing on hard snow. The blade run borrows the spray at the end.
spot("ski_tips",
     (0.000, "stamp", 0.328, 0.701, 0.704, -1),
     (0.005, "paper", 0.078, 0.689, 1.152, -7),
     (0.015, "ice", 6.357, 7.465, 1.296, -4),
     (0.216, "chirp", 0.412, 0.854, 1.936, -8))
spot("skates",
     (0.000, "ice", 8.253, 9.304, 1.754, -1),
     (0.062, "slide", 0.418, 1.165, 2.179, -6),
     (0.482, "ice", 6.119, 7.493, 1.612, -2),
     (0.559, "paper", 0.074, 0.639, 1.199, -8))

spot("clapper",
     (0.000, "wood", 0.778, 0.978, 1.194, 0),
     (0.006, "wood", 2.318, 2.543, 1.101, -2),
     (0.028, "clicks", 0.28, 1.616, 1.469, -8),
     (0.107, "zip", 0.229, 0.916, 1.294, -11))
spot("stonecut",
     (0.000, "pans", 2.091, 2.589, 1.413, -1),
     (0.024, "boulder", 0.637, 1.648, 1.569, -4),
     (0.119, "pans", 2.095, 2.682, 1.398, -14),
     (0.364, "gravel", 1.853, 2.608, 1.081, -6))

# One comically short blast, then the drain cover drops back into place.
spot("manhole",
     (0.000, "pans", 2.095, 2.5, 0.91, -8),
     (0.041, "klaxon", 0.031, 0.392, 0.769, -3),
     (0.068, "airhorn", 0.125, 0.467, 0.927, -5),
     (0.523, "pans", 2.802, 3.266, 0.731, -2))

spot("trampoline",
     (0.000, "rubber", 0.165, 0.471, 0.691, -3),
     (0.012, "coil", 0.194, 1.26, 1.689, -1),
     (0.065, "confetti", 0.108, 0.731, 1.622, -6))
spot("solenoid",
     (0.000, "pump", 2.442, 3.008, 1.282, -4),
     (0.042, "magnet", 0.297, 1.85, -1.434, -1),
     (0.402, "socket", 0.636, 1.34, 1.678, -6),
     (0.802, "clicks", 2.012, 2.625, 1.163, -4))
spot("bumper",
     (0.000, "woodfall", 0.324, 0.684, 0.798, -2),
     (0.026, "rubber", 0.187, 0.78, 0.977, -4),
     (0.217, "coil", 0.119, 1.175, 1.212, 0))

# A thunderhead small enough to fit under the umbrella.
spot("raincloud",
     (0.000, "confetti", 0.087, 0.766, 0.717, -6),
     (0.033, "boulder", 0.71, 1.728, 0.756, -5),
     (0.219, "rain", 3.624, 5.427, 1.323, 0),
     (0.654, "drop", 0.247, 0.782, 1.274, -6))

# The angler gets a bite. The small harbour boats answer with a bell.
spot("strike",
     (0.000, "clicks", 0.41, 1.064, 1.792, -2),
     (0.085, "water", 0.049, 0.712, 1.163, -3),
     (0.322, "drop", 0.225, 0.911, 1.662, -1))
spot("packet",
     (0.000, "lock", 0.164, 0.527, 1.563, -9),
     (0.041, "service", 0.178, 1.809, 1.266, -1),
     (0.358, "pans", 2.098, 2.689, 1.53, -8))

# The axle turns and the paddles empty themselves.
spot("millrace",
     (0.000, "woodgate", 1.021, 1.775, 0.934, -6),
     (0.087, "water", 1.342, 2.154, 1.173, -2),
     (0.628, "wood", 0.765, 0.969, 0.987, -7),
     (0.746, "water", 2.674, 3.537, 1.182, -3))
