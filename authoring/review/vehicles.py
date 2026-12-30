"""Garage driving views, attachment points, motion and silhouette changes."""

from specialist import *
from rig_seats import truck_seats
from faces11 import RIGS


def build(ident, family, index, name, fn):
    if ident == 1:
        bluebell()
    elif ident == 2:
        trike()
    elif ident in (3, 5):
        short_engine(ident == 3)
    elif ident in (4, 6, 7):
        {4: orchard, 6: longdeck, 7: bogger}[ident]()
    elif ident in range(9, 15):
        heavy_truck(ident)
    elif ident == 18:
        courier()
    elif ident == 19:
        steamer()
    elif ident == 20:
        warehouse()
    elif ident == 22:
        low_loader()
    elif ident == 23:
        quarry()
    elif ident == 24:
        hover()
    elif ident in (17, 21):
        open_runabout(ident == 17)
    elif ident in (15, 16):
        (harbor if ident == 15 else snowcat)()
    else:
        fn(index, name)


def finish(ident, family, index, name):
    if ident in RIGS:
        source.model.face = RIGS[ident]
    truck_seats(ident)
    if ident >= 15:
        clear_moving(
            (
                "Wheel_",
                "Tailgate",
                "Propeller_",
                "Snowblade",
                "Ramp_",
                "Lift",
                "Tipper",
                "Jet_",
            )
        )
    if ident == 8:
        hill_farm()
    if ident in (2, 3, 5):
        note(
            clearance=[
                key
                for key in source.model.parts
                if key.startswith(("Wheel_", "Door_", "Tailgate"))
            ]
        )
    if ident == 1:
        edit(
            "Rear step, exhaust bore, tow ball and separate left and right lamp markers"
        )
