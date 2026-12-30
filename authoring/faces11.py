"""One face for each lorry, van and bus.

The recipes share a chassis and cab. This table gives every vehicle its own
nose, windscreen lean, roof and lamps. `shape` is applied at export by
askew.Cab; the other fields choose the fittings while the cab is built.

snout   metres the panel below the windscreen reaches forward
pinch   how much that nose narrows, 0 to 1
droop   metres the nose tip falls, for a sloping bonnet
lean    metres the roof moves forward (+) or back (-)
flare   extra width at the roof, dome closes the crown again
lift    extra cab height as a share of the glazing
"""

from dataclasses import dataclass


@dataclass
class Face:
    shape: dict
    lamp: int = 0
    r: float = 0.15
    spread: float = 0.72
    raise_: float = 0.0
    grille: tuple = (0.42, 0.36, 0, 5)
    extra: str = ""


FACES = {
    # Vans
    1160: Face(dict(snout=0.42, pinch=0.1, lean=-0.1, lift=0.05), 1, 0.15, 0.66, 0, (0.4, 0.3, 0, 4)),
    1161: Face(dict(snout=0.3, pinch=0.3, droop=0.1, dome=0.16, lean=0.02, lift=0.12), 0, 0.185, 0.6, 0.02, (0.24, 0.3, 1, 7), "lips"),
    1162: Face(dict(snout=0.12, pinch=0.16, flare=-0.16, dome=0.05, lift=0.2, lean=-0.04), 0, 0.2, 0.62, 0.0, (0.26, 0.12, 0, 2), "lashes"),
    1163: Face(dict(snout=0.02, pinch=0.06, lean=0.42, flare=0.02), 0, 0.17, 0.7, 0.0, (0.2, 0.2, 0, 3), "vee"),
    1164: Face(dict(snout=0.24, pinch=0.2, flare=-0.05, dome=0.12, lean=-0.2, lift=0.08), 0, 0.165, 0.66, 0.05, (0.36, 0.16, 1, 11), "lips"),
    # Buses. The school bus already has its own bonnet.
    1165: Face(dict(snout=0.32, pinch=0.16, droop=0.1, lean=-0.36, dome=0.05), 0, 0.15, 0.68, 0.02, (0.2, 0.36, 1, 6), "vee"),
    1167: Face(dict(snout=0.03, pinch=0.05), 0, 0.155, 0.72, 0.0, (0.3, 0.44, 1, 9)),
    1168: Face(dict(snout=0.12, pinch=0.24, lean=-0.3, dome=0.06), 0, 0.2, 0.0, 0.06, (0.62, 0.1, 0, 2), "single"),
    1169: Face(dict(snout=0.46, pinch=0.24, droop=0.14, lean=-0.08), 0, 0.17, 0.66, 0.06, (0.24, 0.4, 1, 7)),
    # Lorries
    1170: Face(dict(snout=0.1, pinch=0.04, lean=0.12), 2, 0.12, 0.7, 0.0, (0.46, 0.46, 1, 12), "visor"),
    1171: Face(dict(snout=0.1, pinch=0.24, flare=-0.12, dome=0.14, lift=0.16, lean=-0.06), 0, 0.2, 0.62, 0.03, (0.3, 0.1, 0, 2)),
    1172: Face(dict(snout=0.02, flare=0.07, lean=0.3, lift=-0.12), 1, 0.13, 0.74, -0.06, (0.62, 0.3, 0, 5)),
    1173: Face(dict(snout=0.72, pinch=0.2, droop=0.12, lift=0.02), 0, 0.17, 0.78, 0.02, (0.34, 0.44, 1, 9)),
    1174: Face(dict(snout=0.42, pinch=0.3, droop=0.2, lean=-0.4, dome=0.08, lift=0.06), 0, 0.15, 0.62, 0.0, (0.5, 0.18, 0, 3)),
    1175: Face(dict(snout=0.6, pinch=0.3, droop=0.0, lift=-0.04), 0, 0.18, 0.86, 0.04, (0.24, 0.52, 1, 7), "visor"),
    1176: Face(dict(snout=0.34, pinch=0.34, droop=0.08, flare=0.05, lift=0.08), 0, 0.19, 0.6, 0.04, (0.3, 0.2, 0, 3), "lashes"),
    1177: Face(dict(snout=0.22, pinch=0.12, flare=-0.18, lift=0.14, lean=-0.1), 0, 0.14, 0.8, 0.05, (0.26, 0.24, 0, 4)),
    1178: Face(dict(snout=0.0, flare=0.1, lift=0.2, lean=0.1), 2, 0.105, 0.66, 0.05, (0.5, 0.3, 1, 10), "visor"),
    1179: Face(dict(snout=0.86, pinch=0.16, droop=0.04, lift=-0.04, lean=-0.05), 1, 0.14, 0.78, 0.0, (0.4, 0.56, 1, 11), "stacks"),
}

# Cars keep their own lamps and trim, so only the shape changes.
CARS = {
    1150: dict(snout=-0.1, pinch=0.16),
    1151: dict(snout=0.14, lift=0.14, flare=0.05),
    1152: dict(snout=0.4, lift=-0.12, lean=-0.1, droop=0.04),
    1153: dict(snout=0.06, pinch=0.12, droop=0.1, lift=-0.06, lean=-0.14, flare=-0.06),
    1154: dict(snout=-0.1, lift=0.42, dome=0.07, lean=0.06),
    1155: dict(snout=0.34, lift=0.1, flare=0.05),
    1156: dict(snout=0.42, pinch=0.3, droop=0.08),
    1157: dict(snout=-0.08, pinch=0.1, lift=0.14, dome=0.1),
    1158: dict(snout=0.1, lift=0.18, flare=0.07),
    1159: dict(snout=0.3, pinch=0.1, lift=-0.06),
}

# The player's trucks. The big rigs share one cab, 4 and 6 share Bluebell's.
# Bluebell herself (1) keeps her true shape.
# The ledge fits the gap between the grille and the belt trim.
BIG = dict(end=-0.81, front=-3.06, axle=-2.45, waist=1.687, top=2.787, deck=0.809, full=True, step=0.012)
SMALL = dict(end=0.17, front=-2.26, axle=-1.76, waist=1.28, top=2.14, deck=0.48, full=True)
RIGS = {
    4: dict(SMALL, snout=-0.06, pinch=0.16, lift=0.16, dome=0.05),
    # Same length as before, so the runaway piano job keeps its balance.
    6: dict(SMALL, pinch=0.08, lift=-0.14, lean=-0.1, flare=0.05),
    # The canopy and sleeper run on behind the cab, so those roofs stay put.
    9: dict(BIG, snout=0.26),
    10: dict(BIG, snout=0.5, pinch=0.24, droop=0.1),
    11: dict(BIG, snout=0.05, pinch=0.1, lean=0.12, flare=-0.08),
    12: dict(BIG, snout=0.7, pinch=0.14, droop=0.04, lift=-0.05),
    13: dict(BIG, snout=0.85, pinch=0.2, droop=0.06),
    # The condenser hangs over this roof.
    14: dict(BIG, snout=0.2, pinch=0.26, droop=0.1),
}
