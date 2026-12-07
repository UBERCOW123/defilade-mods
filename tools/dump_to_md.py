"""Turn a DefiladeSE API dump into a readable Markdown reference.

Usage:
    python -I tools/dump_to_md.py <defilade_api_dump.json> [out.md]

Default output: docs/game-api.md (next to this tools/ folder).
Re-run after each new dump (take one mid-match to see unit/vehicle classes).
"""
import json
import re
import sys
from pathlib import Path

TOPICS = {
    "Economy (supply, manpower, tickets)": r"suppl|manpower|ticket|sandbag|money|cost|income|budget",
    "Soldiers & squads": r"soldier|squad|infantry|\bmen\b|_men|morale|suppress|wound|medic",
    "Vehicles": r"vehicle|tank|apc|heli|track|hull|turret|cannon",
    "Strikes & artillery": r"strike|artillery|arty|nuke|bomb|mortar|airstrike|ordnance",
    "Fog of war & vision": r"fog|vision|visib|spot|reveal|sight",
    "Camera": r"cam_|camera|zoom|pitch",
    "Bases, FOBs & building": r"fob|base|build|trench|fortif|placement",
    "Flags & capture": r"flag|capture|conquest|objective",
    "Time & pause": r"time_scale|pause|slowmo|speed",
    "Teams & factions": r"team|faction|bluefor|opfor",
    "Match & menus": r"match|menu|lobby|skirmish|sandbox|map_",
    "Multiplayer / net": r"net_|_net|steam|peer|rpc|sync",
    "Weather & environment": r"weather|rain|snow|wind|sun|light|env",
}

TYPE_NAMES = {0: "nil", 1: "bool", 2: "int", 3: "float", 4: "String", 5: "Vector2",
              9: "Vector3", 20: "Color", 24: "Object", 27: "Dictionary", 28: "Array"}


def fmt_prop(p):
    t = TYPE_NAMES.get(p.get("type"), str(p.get("type")))
    sample = str(p.get("sample", "")).replace("|", "\\|").replace("\n", " ")[:60]
    return f"| `{p['name']}` | {t} | `{sample}` |"


def node_section(node, depth=0):
    out = []
    title = node.get("path") or node.get("name")
    out.append(f"{'#' * min(2 + depth, 4)} {title}")
    out.append(f"class `{node.get('class')}` · script `{node.get('script') or '-'}`  ")
    props = node.get("properties", [])
    methods = node.get("methods", [])
    out.append(f"{len(props)} properties · {len(methods)} methods · signals: "
               f"{', '.join(node.get('signals', [])) or 'none'}\n")
    return out, props, methods


def main():
    src = Path(sys.argv[1])
    dst = Path(sys.argv[2]) if len(sys.argv) > 2 else Path(__file__).resolve().parent.parent / "docs" / "game-api.md"
    d = json.loads(src.read_text(encoding="utf-8"))

    lines = [
        "# Defilade game API (generated)",
        "",
        f"From `{src.name}` dumped {d.get('dumped_at')} · Godot {d['godot_version']['string']} · "
        f"DefiladeSE {d.get('defiladese_version')}. Regenerate with `tools/dump_to_md.py`.",
        "",
        "Read/write with `api.get_game_prop(name)` / `api.set_game_prop(name, value)`, "
        "call methods with `api.get_game().call(\"name\", args...)`.",
        "",
    ]

    main_node = d["scene_tree"][0]
    _, props, methods = node_section(main_node)

    lines.append("## Main (`game.gd`) by topic\n")
    for topic, pat in TOPICS.items():
        rx = re.compile(pat, re.I)
        tp = [p for p in props if rx.search(p["name"])]
        tm = [m for m in methods if rx.search(m.split("(")[0])]
        if not tp and not tm:
            continue
        lines.append(f"### {topic}\n")
        if tp:
            lines += ["| property | type | value at dump |", "|---|---|---|"]
            lines += [fmt_prop(p) for p in tp]
            lines.append("")
        if tm:
            lines.append("Methods: " + ", ".join(f"`{m}`" for m in tm))
            lines.append("")

    lines.append("## Main: all properties\n")
    lines += ["| property | type | value at dump |", "|---|---|---|"]
    lines += [fmt_prop(p) for p in props]
    lines.append("\n## Main: all methods\n")
    lines += [f"- `{m}`" for m in methods]

    lines.append("\n## Other nodes\n")

    def walk(node, depth):
        if not isinstance(node, dict):  # dumps can contain null children
            return
        if depth > 0 or node is not main_node:
            hdr, p, m = node_section(node, 1)
            lines.extend(hdr)
            if p:
                lines.append("<details><summary>properties</summary>\n")
                lines.extend(["| property | type | value at dump |", "|---|---|---|"])
                lines.extend(fmt_prop(x) for x in p)
                lines.append("\n</details>\n")
            if m:
                lines.append("<details><summary>methods</summary>\n")
                lines.extend(f"- `{x}`" for x in m)
                lines.append("\n</details>\n")
        for c in node.get("children", []):
            walk(c, depth + 1)

    for root in d["scene_tree"]:
        if root.get("name") != "DefiladeSE":
            walk(root, 0)

    dst.parent.mkdir(parents=True, exist_ok=True)
    dst.write_text("\n".join(lines), encoding="utf-8")
    print(f"Wrote {dst} ({len(props)} Main properties, {len(methods)} Main methods)")


if __name__ == "__main__":
    main()
