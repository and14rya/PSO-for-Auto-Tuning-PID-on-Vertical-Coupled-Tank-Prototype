"""Generate orifice caps that slide over the brass hose nipple (OD 8.54 mm).

Each cap: socket (open end) that fits over the nipple, closed end plate with
a centered orifice hole. Plate lies on the print bed (z = 0) so the hole prints
round. Outputs STEP (editable solid for Fusion) and STL (for slicing).
"""
import sys
from pathlib import Path

import cadquery as cq

OUT = Path(sys.argv[1])
OUT.mkdir(parents=True, exist_ok=True)

NIPPLE_OD = 8.54
CLEARANCE = 0.21          # socket ID = 8.75 mm
SOCKET_ID = NIPPLE_OD + CLEARANCE
WALL = 2.0
CAP_OD = SOCKET_ID + 2 * WALL   # 12.75 mm
PLATE = 2.0               # thickness of end plate holding the orifice
SOCKET_DEPTH = 14.0
CHAMFER = 0.6             # lead-in chamfer at socket entrance

SIZES = [1.5, 1.8, 2.0, 2.5, 3.0, 3.5, 4.0, 4.5]


def make_cap(hole_d: float) -> cq.Workplane:
    total_h = PLATE + SOCKET_DEPTH
    body = cq.Workplane("XY").circle(CAP_OD / 2).extrude(total_h)
    socket = (
        cq.Workplane("XY")
        .workplane(offset=PLATE)
        .circle(SOCKET_ID / 2)
        .extrude(SOCKET_DEPTH)
    )
    body = body.cut(socket)
    body = body.faces(">Z").edges("not %LINE").edges(
        cq.selectors.RadiusNthSelector(0)
    ).chamfer(CHAMFER)
    hole = cq.Workplane("XY").circle(hole_d / 2).extrude(PLATE)
    return body.cut(hole)


def tag(d: float) -> str:
    return f"{d:.1f}".replace(".", "_")


parts = {}
for d in SIZES:
    cap = make_cap(d)
    parts[d] = cap
    name = f"cap_orifice_{tag(d)}mm"
    cq.exporters.export(cap, str(OUT / f"{name}.step"))
    cq.exporters.export(cap, str(OUT / f"{name}.stl"), tolerance=0.01, angularTolerance=0.1)

# One print plate with all sizes in a 4 x 2 grid, 18 mm pitch.
plate = None
for i, d in enumerate(SIZES):
    x = (i % 4) * 18.0
    y = (i // 4) * 18.0
    moved = parts[d].translate((x, y, 0))
    plate = moved if plate is None else plate.union(moved)
cq.exporters.export(plate, str(OUT / "cap_orifice_ALL_plate.step"))
cq.exporters.export(plate, str(OUT / "cap_orifice_ALL_plate.stl"), tolerance=0.01, angularTolerance=0.1)

print("socket ID", SOCKET_ID, "cap OD", CAP_OD, "height", PLATE + SOCKET_DEPTH)
