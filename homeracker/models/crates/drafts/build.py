"""Rebuild and check a crate draft: python build.py 11-flat-seat

Exports the STLs, renders the pictures, runs the fit checks and writes report.txt.
Exits with 1 when a check fails. Works for drafts from round 11 on.
"""

import collections
import hashlib
import math
import re
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

DRAFTS = Path(__file__).resolve().parent
OPENSCAD_DIR = DRAFTS.parents[2] / "bin" / "openscad"
OPENSCAD = next((p for p in (OPENSCAD_DIR / "openscad.com", OPENSCAD_DIR / "openscad") if p.exists()), None)

PARTS = {"crate_lower": "lower", "crate_upper": "upper", "splice_bar": "splice"}

VIEWS = {
    "closed": ("29,29,-5,70,0,25,230", {}),
    "splice_side": ("29,29,-5,70,0,205,230", {}),
    "exploded": ("29,29,5,72,0,40,290", {"gap": 24}),
    "exploded_splice_side": ("29,29,5,72,0,220,290", {"gap": 24}),
    "cradle_section": ("29,0,2,90,0,90,75", {"cut": "middle"}),
    "cradle_close": ("29,0,14,65,0,60,80", {"gap": 12}),
    "pin_section": ("29,58,-12,90,0,180,110", {"cut": "hole"}),
}

# Splice bar insertion, [outwards, up] in mm
SPLICE_PATH = [(0, 0), (0, 1.5), (0, 3), (0.8, 3.8), (1.6, 4.6), (2.5, 4.6), (3.5, 4.6), (5, 4.6), (7, 4.6), (9, 4.6)]

# name, parameters, expected overlap: "free", "touch" (no volume) or "blocked"
CHECKS = [
    ("crates stacked", {"clash": "crates"}, "touch"),
    ("pin in ribs", {"clash": "pin"}, "free"),
    ("pin in splice bar", {"clash": "pin_splice"}, "free"),
    ("splice bar pulled straight out", {"clash": "splice", "slide": 0.6}, "blocked"),
    *((f"splice bar out {o} up {u}", {"clash": "splice", "slide": o, "slide_z": u}, "free") for o, u in SPLICE_PATH),
    *(
        (f"latch turned {a} deg, {-s}mm back", {"clash": "latch_open", "turn": a, "slide": s}, "free")
        for a in (0, 20, 45, 70, 90, 120)
        for s in (0, -1.1)
    ),
]


def openscad(scad, output, params, *options):
    """Run OpenSCAD and return its log. Raises when it fails for any reason but an empty result."""
    defines = [f"-D{k}={chr(34) + v + chr(34) if isinstance(v, str) else v}" for k, v in params.items()]
    output.unlink(missing_ok=True)
    run = subprocess.run(
        [str(OPENSCAD), str(scad), "-o", str(output), *options, *defines], capture_output=True, text=True, check=False
    )
    log = run.stdout + run.stderr
    if not output.exists() and "object is empty" not in log or "WARNING" in log:
        raise RuntimeError(f"{output.name}: {log}")
    return log


def measure(stl):
    """Return size, volume, body count, open edges and area steeper than 45 degrees of an ASCII STL."""
    points = [tuple(map(float, line.split()[1:])) for line in stl.read_text().splitlines() if "vertex" in line]
    edges, parent, volume, steep = collections.Counter(), {}, 0, 0
    low = [min(p[i] for p in points) for i in range(3)]
    high = [max(p[i] for p in points) for i in range(3)]

    def find(node):
        while parent.setdefault(node, node) != node:
            node = parent[node]
        return node

    for i in range(0, len(points), 3):
        a, b, c = points[i : i + 3]
        for start, end in ((a, b), (b, c), (c, a)):
            edges[frozenset((start, end))] += 1
            parent[find(start)] = find(end)
        u, v = ([q[k] - a[k] for k in range(3)] for q in (b, c))
        normal = [u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0]]
        length = math.hypot(*normal)
        volume += sum(a[k] * normal[k] for k in range(3)) / 6
        on_bed = max(a[2], b[2], c[2]) < low[2] + 0.02
        if length > 1e-9 and not on_bed and normal[2] / length < -math.sin(math.radians(46)):
            steep += length / 2
    return {
        "size": [round(high[i] - low[i], 2) for i in range(3)],
        "volume": volume,
        "bodies": len({find(node) for node in list(parent)}),
        "open": sum(1 for count in edges.values() if count % 2),
        "steep": steep,
    }


def export(folder, name, part):
    """Export one part. Return its report line and whether it is a single closed body."""
    stl = folder / f"{name}.stl"
    openscad(folder / "seam.scad", stl, {"part": part}, "--export-format=asciistl")
    m = measure(stl)
    digest = hashlib.sha256(stl.read_text().encode()).hexdigest()[:12]
    line = f"{name}: {m['size']} mm, {m['volume'] / 1000:.2f} cm3, {m['steep']:.1f} mm2 steeper than 45 deg, sha {digest}"
    return line, m["bodies"] == 1 and m["open"] == 0


def check(folder, index):
    """Run one fit check. Return its report line and whether the result is the expected one."""
    name, params, expected = CHECKS[index]
    stl = folder / f"check_{index}.stl"
    openscad(folder / "seam.scad", stl, {"part": "clash", **params}, "--export-format=asciistl")
    volume = abs(measure(stl)["volume"]) if stl.exists() else None
    stl.unlink(missing_ok=True)
    result = "free" if volume is None else "touch" if volume < 0.01 else "blocked"
    return f"{name}: {result}", result == expected


def render(folder, name):
    """Render one picture."""
    camera, params = VIEWS[name]
    options = ["--render", "--imgsize=1400,1000", "--colorscheme=Tomorrow", "--projection=o", f"--camera={camera}"]
    openscad(folder / "seam.scad", folder / f"{name}.png", {"part": "preview", **params}, *options)


def main():
    """Build the draft folder given on the command line."""
    folder = DRAFTS / sys.argv[1]
    latch_id = re.search(r"latch_id=(\d+)", (folder / "seam.scad").read_text(encoding="utf-8")).group(1)
    parts = {**PARTS, f"latch_{latch_id}_TPU": "latch"}
    version = subprocess.run([str(OPENSCAD), "--version"], capture_output=True, text=True, check=True)
    with ThreadPoolExecutor(8) as pool:
        pictures = [pool.submit(render, folder, name) for name in VIEWS]
        results = [*pool.map(lambda item: export(folder, *item), parts.items()), *pool.map(lambda i: check(folder, i), range(len(CHECKS)))]
        for picture in pictures:
            picture.result()
    lines = [f"{'ok  ' if passed else 'FAIL'} {line}" for line, passed in results]
    report = "\n".join([(version.stdout + version.stderr).strip(), *lines]) + "\n"
    (folder / "report.txt").write_text(report, encoding="utf-8", newline="\n")
    print(report)
    return 0 if all(passed for _, passed in results) else 1


if __name__ == "__main__":
    sys.exit(main())
