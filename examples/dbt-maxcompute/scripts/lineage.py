"""Render only the local example's seed/model names and direct dependencies."""
import argparse
import json
from html import escape
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def render(nodes):
    assets = {k: v for k, v in nodes.items()
              if v["package_name"] == "harness_demo" and v["resource_type"] in {"seed", "model"}}
    if not assets:
        raise ValueError("Missing harness_demo models. Run dbt parse first.")
    layers = {}
    columns = []
    while len(layers) < len(assets):
        ready = []
        for key, node in sorted(assets.items()):
            parents = node["depends_on"].get("nodes", [])
            if key not in layers and all(p in layers for p in parents):
                ready.append((key, parents))
        if not ready:
            raise ValueError("Missing dependency or cycle in example")
        cards = []
        for key, parents in ready:
            layers[key] = len(columns)
            node = assets[key]
            links = "".join(f'<a href="#{escape(p)}">{escape(assets[p]["name"])}</a>'
                            for p in sorted(parents))
            kind = "种子表" if node["resource_type"] == "seed" else "模型"
            cards.append(f'<article id="{escape(key)}"><small>{kind}</small>'
                         f'<h2>{escape(node["name"])}</h2>{links or "无上游依赖"}</article>')
        columns.append(f'<section><h3>第 {len(columns)+1} 层</h3>{"".join(cards)}</section>')
    return """<!doctype html>
<html lang="zh-CN"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>dbt 示例 · 模型依赖</title>
<style>
body{background:#f4f6f8;color:#152b38;font:16px/1.6 system-ui;margin:4vw}
main{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(100%,250px),1fr));gap:20px}
article{background:white;border:1px solid #d7e0e4;border-radius:12px;padding:18px;margin-block:12px}
article:target{outline:3px solid #077164;background:#e5f9f1}
small,h3{color:#486271}h2{font:600 16px/1.4 monospace;overflow-wrap:anywhere;margin:6px 0 14px}
a{display:block;color:#00685c;overflow-wrap:anywhere}a:before{content:"↖ "}
</style>
<h1>模型依赖 · 合成示例</h1>
<p>按依赖深度排列。点击模型下方的链接可定位直接上游。独立冒烟模型 stg_test 无需输入表。</p>
<main>""" + "\n".join(columns) + "</main></html>\n"


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    manifest = json.loads((ROOT / "target/manifest.json").read_text(encoding="utf-8"))
    output = ROOT / "dependency-viz.html"
    html = render(manifest["nodes"])
    if args.check:
        if output.read_text(encoding="utf-8") != html:
            raise SystemExit("Lineage has changed. Run python scripts/lineage.py")
    else:
        output.write_text(html, encoding="utf-8")
