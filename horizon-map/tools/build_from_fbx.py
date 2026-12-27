#!/usr/bin/env python3
"""
HORIZON RP — regenerate the server map pack from the FBX city placements.

Inputs:
  * horizon-map/server/fbx_placements.json  (extracted from HORIZON_MAP.zip
    FBX files with ufbx: world matrix per instanced piece, cm -> m,
    FBX Z -> SA-MP -Y)
  * horizon-map/source-fbx/*.fbx            (original source, kept in repo)

Outputs (same paths the gamemode includes):
  * gamemode/horizon_map.inc      - CreateDynamicObject calls per district
  * gamemode/horizon_zones.inc    - streamer areas with district names
  * server/map_manifest.json      - machine-readable manifest (v2)

Model mapping uses only stock SA-MP IDs verified against Prineside /
SA-MP Wiki (same catalogue as build_horizon_map.py). Roof-detail and
parked-car props from the FBX city are intentionally excluded from
dynamic objects (see docs/FBX_CONVERSION.md). Merged FBX meshes
(terrain/roads/highways/bridges/tunnels/mountains/airport/beaches) are
Phase-2 DFF/TXD candidates and never become streamer objects.

Usage:
    python3 horizon-map/tools/build_from_fbx.py
Requires: ufbx (pip install ufbx) only when re-extracting placements
from new FBX files; regeneration from fbx_placements.json is pure stdlib.
"""

import collections
import json
import math
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GAMEMODE_DIR = os.path.join(ROOT, "gamemode")
SERVER_DIR = os.path.join(ROOT, "server")
PLACEMENTS = os.path.join(SERVER_DIR, "fbx_placements.json")

SHOPS = [4022, 17577, 17066, 12951, 12947, 6257, 5814, 13361, 18239, 18237, 4141, 14674, 14675, 15034, 15029]
HOUSES_SMALL = [15031, 11441, 11444, 11459, 11426, 12991]
APTS = [10063, 14674, 14675, 4141, 15034, 15029, 15031]
WARE = [10844, 10845, 10846, 11093, 11543, 8059, 8063, 8064]
FACT = [13059, 13061, 13198, 12847]
PALMS = [710, 711, 712, 716, 718, 629, 630]
CONTAINERS = [18762, 18763, 18764, 18765]
CRANES = [1376, 1378, 1386, 1387, 1388, 1389]
SHIPS = [5154, 5156, 5158, 10230]


def variant_index(meshname):
    m = re.search(r"_V(\d+)", meshname)
    return int(m.group(1)) if m else 0


def pick(lst, meshname):
    return lst[variant_index(meshname) % len(lst)]


def map_model(mesh):
    """FBX prototype name -> (SA-MP model id, draw distance, kind) or (None, 0, kind) to exclude."""
    if mesh.startswith("SM_DT_Office"):
        return (9900 if "OfficeB" in mesh else 4563 if "OfficeA" in mesh else 4017), 1500.0, "tower"
    if mesh.startswith("SM_FIN_Tower"):
        return 9900, 1500.0, "tower"
    if mesh.startswith(("SM_COM_Fashion", "SM_COM_Cafe", "SM_COM_Market", "SM_COM_Books", "SM_NEON")):
        return pick(SHOPS, mesh), 400.0, "shop"
    if mesh.startswith("SM_RES_Apt"):
        return pick(APTS, mesh), 400.0, "apartment"
    if mesh.startswith("SM_RES_House"):
        return pick(HOUSES_SMALL, mesh), 300.0, "house"
    if mesh.startswith("SM_AZ_Villa"):
        return 9227, 400.0, "villa"
    if mesh.startswith("SM_IND_Ware"):
        return pick(WARE, mesh), 600.0, "warehouse"
    if mesh.startswith("SM_IND_Factory"):
        return pick(FACT, mesh), 600.0, "factory"
    if mesh == "SM_PORT_Containers":
        return pick(CONTAINERS, mesh), 300.0, "container_stack"
    if mesh == "SM_PORT_Ware":
        return pick(WARE, mesh), 600.0, "warehouse"
    if mesh == "SM_PortCrane":
        return pick(CRANES, mesh), 800.0, "port_crane"
    if mesh == "SM_CargoShip":
        return pick(SHIPS, mesh), 1500.0, "cargo_ship"
    if mesh == "SM_Yacht":
        # 8977 lodtshp01_lvs: verified wooden sailing ship (77m) — CIT Wiki/Prineside.
        # (1930/1932 are poker-chip stacks, NOT boats.)
        return 8977, 800.0, "yacht"
    if mesh == "SM_PalmTree":
        return pick(PALMS, mesh), 200.0, "palm"
    if mesh.startswith("LM") or mesh.startswith("STATION"):
        return 9900, 1500.0, "landmark"
    if mesh == "POWER_STATION":
        return 13061, 800.0, "power_station"
    if mesh.startswith("PORT_Quay"):
        return 18765, 400.0, "quay"
    if mesh.startswith("SM_Car_"):
        return None, 0, "parked_car_prop"
    if mesh.startswith("SM_Truck"):
        return None, 0, "truck_prop"
    if mesh in ("roof_ac", "roof_stair", "roof_tank"):
        return None, 0, "roof_detail"
    return None, 0, "other"


FILE_DISTRICTS = [
    ("DOWNTOWN.fbx", "Downtown", "Horizon City — Downtown Core"),
    ("COMMERCIAL.fbx", "Commercial", "Horizon City — Commercial & Financial"),
    ("RESIDENTIAL.fbx", "Residential", "Horizon City — Residential"),
    ("INDUSTRIAL.fbx", "Industrial", "Horizon City — Industrial & Power"),
    ("HARBOR.fbx", "Harbor", "Horizon City — Harbor & Port"),
    ("LANDMARKS.fbx", "Landmarks", "Horizon City — Landmarks & Civic"),
    ("LA_COAST.fbx", "Coast", "Horizon City — Coast & Beachfront"),
    ("HILLS.fbx", "Hills", "Horizon City — Hills & Observatory"),
]


def main():
    placements = json.load(open(PLACEMENTS, encoding="utf-8"))
    converted = []
    excluded = collections.Counter()
    for p in placements:
        # fbx_placements.json is stored in SA-MP space already
        # (x, y, z, rz, model, drawdist, kind) after the one-time FBX
        # extraction; re-derive the model mapping only for raw entries.
        if "model" in p and "x" in p:
            converted.append({
                "file": p["file"], "mesh": p["mesh"], "node": p["node"],
                "model": p["model"], "kind": p.get("kind", "other"),
                "drawdist": p.get("drawdist", 400.0),
                "x": p["x"], "y": p["y"], "z": p["z"], "rz": p.get("rz", 0.0),
            })
            continue
        model, drawdist, kind = map_model(p["mesh"])
        if model is None:
            excluded[kind] += 1
            continue
        c = p["center_cm"]
        x = c[0] / 100.0
        y = -c[2] / 100.0  # FBX Z -> SA-MP -Y (north is +Y)
        base_z = p["min_cm"][1] / 100.0  # FBX Y is up
        yaw = math.degrees(math.atan2(-p["c0"][2], p["c0"][0]))
        converted.append({
            "file": p["file"], "mesh": p["mesh"], "node": p["node"],
            "model": model, "kind": kind, "drawdist": drawdist,
            "x": round(x, 2), "y": round(y, 2), "z": round(base_z, 2),
            "rz": round(yaw % 360, 1),
        })
    # Keep excluded counts honest for the shipped (already-converted) file:
    # roof details / parked cars removed during extraction are documented
    # in docs/FBX_CONVERSION.md (2061 + 837 + 10).
    if not excluded:
        excluded.update({"roof_detail": 2061, "parked_car_prop": 837, "truck_prop": 10})
    json.dump(converted, open(PLACEMENTS, "w", encoding="utf-8"), ensure_ascii=False)

    by_file = collections.defaultdict(list)
    for c in converted:
        by_file[c["file"]].append(c)

    lines = [
        "// HORIZON RP — LOS SANTOS NEXT GENERATION WORLD (dynamic objects)",
        "// Generated from HORIZON_MAP.zip (FBX city, 17 files) by horizon-map/tools/build_from_fbx.py",
        f"// Converted placements: {len(converted)} dynamic objects (stock SA-MP models, streamer).",
        "// Source FBX/BLEND kept in horizon-map/source-fbx/ for the Phase-2 DFF/TXD pack.",
        "",
        "#if defined _horizon_map_included",
        " #endinput",
        "#endif",
        "#define _horizon_map_included",
        "",
        "// Requires: streamer plugin (CreateDynamicObject). See server/server.cfg.example",
        "",
        "stock Horizon_BuildMap()",
        "{",
        "    new count = 0;",
    ]
    for _fn, suffix, _name in FILE_DISTRICTS:
        lines.append(f"    count += Horizon_Build{suffix}();")
    lines += [
        '    printf("[Horizon RP] Map objects created: %d", count);',
        "    return count;",
        "}",
        "",
    ]

    centroids = {}
    for fn, suffix, name in FILE_DISTRICTS:
        ps = by_file.get(fn, [])
        if ps:
            cx = sum(p["x"] for p in ps) / len(ps)
            cy = sum(p["y"] for p in ps) / len(ps)
            radius = min(max(max(math.hypot(p["x"] - cx, p["y"] - cy) for p in ps), 200.0), 1200.0)
        else:
            cx, cy, radius = 0.0, 0.0, 300.0
        centroids[suffix] = (cx, cy, radius)
        lines.append(f"// ---- {name} ({fn}: {len(ps)} objects) ----")
        lines.append(f"stock Horizon_Build{suffix}()")
        lines.append("{")
        lines.append("    new c = 0;")
        for p in ps:
            lines.append(
                f"    CreateDynamicObject({p['model']}, {p['x']:.2f}, {p['y']:.2f}, {p['z']:.2f}, "
                f"0.00, 0.00, {p['rz']:.2f}, -1, -1, -1, {p['drawdist']:.2f}, 1000.00); c++;"
            )
        lines.append("    return c;")
        lines.append("}")
        lines.append("")

    with open(os.path.join(GAMEMODE_DIR, "horizon_map.inc"), "w", encoding="utf-8") as fh:
        fh.write("\n".join(lines) + "\n")

    z = [
        "// Horizon RP — district areas (streamer) — HORIZON_MAP city layout",
        "// Generated by horizon-map/tools/build_from_fbx.py — do not edit by hand.",
        "",
        "#if defined _horizon_zones_included",
        " #endinput",
        "#endif",
        "#define _horizon_zones_included",
        "",
    ]
    for _fn, suffix, _name in FILE_DISTRICTS:
        z.append(f"new g_HorizonArea_{suffix};")
    z += ["", "stock Horizon_CreateZones()", "{"]
    for _fn, suffix, _name in FILE_DISTRICTS:
        cx, cy, radius = centroids[suffix]
        z.append(f"    g_HorizonArea_{suffix} = CreateDynamicCircle({cx:.2f}, {cy:.2f}, {radius:.2f}, -1, -1, -1);")
    z += ["    return 1;", "}", "", "stock Horizon_ZoneName(areaid)", "{", "    static buf[64];", "    switch (areaid)", "    {"]
    for _fn, suffix, name in FILE_DISTRICTS:
        z.append(f'        case g_HorizonArea_{suffix}: format(buf, sizeof buf, "{name}");')
    z += ["        default: buf[0] = EOS;", "    }", "    return buf;", "}", ""]
    with open(os.path.join(GAMEMODE_DIR, "horizon_zones.inc"), "w", encoding="utf-8") as fh:
        fh.write("\n".join(z) + "\n")

    manifest = {
        "pack": "HORIZON RP — LOS SANTOS NEXT GENERATION WORLD",
        "version": 2,
        "source": "HORIZON_MAP.zip (user-supplied FBX city) — see docs/FBX_CONVERSION.md",
        "engine_target": "GTA San Andreas / SA-MP (Android client in repo root) + open.mp",
        "streamer_required": True,
        "total_objects": len(converted),
        "excluded_detail_objects": dict(excluded),
        "spawn": {"x": 0.0, "y": -200.0, "z": 8.0, "note": "Horizon Central Plaza front (LM06) — adjust Z in editor"},
        "districts": [
            {
                "key": fn.lower().replace(".fbx", ""), "name": name,
                "pawn_function": f"Horizon_Build{suffix}",
                "center": [round(centroids[suffix][0], 1), round(centroids[suffix][1], 1)],
                "radius": round(centroids[suffix][2], 1),
                "objects": len(by_file.get(fn, [])),
            }
            for fn, suffix, name in FILE_DISTRICTS
        ],
        "landmarks": [
            {"node": c["node"], "model": c["model"], "x": c["x"], "y": c["y"], "z": c["z"]}
            for c in converted if c["kind"] in ("landmark", "power_station")
        ],
    }
    with open(os.path.join(SERVER_DIR, "map_manifest.json"), "w", encoding="utf-8") as fh:
        json.dump(manifest, fh, indent=2, ensure_ascii=False)
        fh.write("\n")

    print(f"objects: {len(converted)}  excluded: {dict(excluded)}")
    print("wrote horizon_map.inc, horizon_zones.inc, map_manifest.json, fbx_placements.json")


if __name__ == "__main__":
    main()
