#!/usr/bin/env python3
"""Inventory Apple-Music reference traces: cluster by screen via chrome strips.

Same screen + different content still shares its top (nav) and bottom
(tab bar / music bar) chrome, while the middle is all dynamic content.
Hashing ONLY those strips groups by screen even when artwork and titles
differ. Full-image hashing would only dedupe near-identical shots.

Usage:
    python3 inventory.py ~/Downloads/airdrop ./output

Output:
    output/inventory.json   per-file sizes + hashes + cluster id
    output/contact_sheet.html   thumbnails grouped by cluster, with a
        per-image screen label dropdown (localStorage) + export-JSON button
    output/thumbs/          small thumbnails referenced by the sheet

Pure stdlib + PIL. Reads traces in place, never modifies them.
"""
import html
import json
import os
import sys
from urllib.parse import quote
from PIL import Image

TOP_STRIP = 300       # px: status bar + nav bar / large title zone
BOTTOM_STRIP = 300    # px: music bar + tab bar zone
CLUSTER_BITS = 10     # max hamming distance on the 128-bit chrome hash


def dhash(img, w=9, h=8):
    g = img.convert("L").resize((w, h), Image.BILINEAR)
    px = list(g.getdata())
    bits = 0
    for y in range(h):
        for x in range(w - 1):
            bits = (bits << 1) | (1 if px[y * w + x + 1] > px[y * w + x] else 0)
    return bits


def chrome_hash(img):
    W, H = img.size
    top = img.crop((0, 0, W, TOP_STRIP))
    bottom = img.crop((0, H - BOTTOM_STRIP, W, H))
    strip = Image.new("RGB", (W, TOP_STRIP + BOTTOM_STRIP))
    strip.paste(top, (0, 0))
    strip.paste(bottom, (0, TOP_STRIP))
    small = strip.convert("L").resize((17, 16), Image.BILINEAR)
    px = list(small.getdata())
    bits = 0
    for y in range(16):
        for x in range(16):
            bits = (bits << 1) | (1 if px[y * 17 + x + 1] > px[y * 17 + x] else 0)
    return bits


def ham(a, b):
    return bin(a ^ b).count("1")


def main():
    traces = sys.argv[1] if len(sys.argv) > 1 else os.path.expanduser("~/Downloads/airdrop")
    out = sys.argv[2] if len(sys.argv) > 2 else "./output"
    os.makedirs(os.path.join(out, "thumbs"), exist_ok=True)

    files = sorted(
        f for f in os.listdir(traces)
        if f.lower().endswith((".png", ".jpg", ".jpeg"))
    )
    entries = []
    for f in files:
        p = os.path.join(traces, f)
        try:
            with Image.open(p) as im:
                im.load()
                size = im.size
                ch = chrome_hash(im)
                full = dhash(im)
        except Exception as e:  # unreadable file: skipped with a warning, never fatal
            print(f"WARN {f}: {e}")
            continue
        entries.append({"file": f, "size": list(size),
                        "chrome": ch, "full": full})
        # thumbnail for the contact sheet (skip if already made)
        tp = os.path.join(out, "thumbs", f + ".jpg")
        if not os.path.exists(tp):
            try:
                with Image.open(p) as im:
                    t = im.convert("RGB")
                t.thumbnail((260, 900), Image.BILINEAR)
                t.save(tp, "JPEG", quality=70)
            except Exception as e:
                print(f"WARN {f}: no thumbnail: {e}")

    # union-find clustering on chrome hash
    parent = list(range(len(entries)))

    def find(a):
        while parent[a] != a:
            parent[a] = parent[parent[a]]
            a = parent[a]
        return a

    def union(a, b):
        ra, rb = find(a), find(b)
        if ra != rb:
            parent[rb] = ra

    for i in range(len(entries)):
        for j in range(i + 1, len(entries)):
            if ham(entries[i]["chrome"], entries[j]["chrome"]) <= CLUSTER_BITS:
                union(i, j)
    clusters = {}
    for i, e in enumerate(entries):
        clusters.setdefault(find(i), []).append(e["file"])
    clist = sorted(clusters.values(), key=len, reverse=True)
    for cid, members in enumerate(clist):
        for f in members:
            next(e for e in entries if e["file"] == f)["cluster"] = cid
    for e in entries:
        e["chrome"] = hex(e["chrome"])
        e["full"] = hex(e["full"])

    with open(os.path.join(out, "inventory.json"), "w") as fh:
        json.dump({"top_strip": TOP_STRIP, "bottom_strip": BOTTOM_STRIP,
                   "files": entries}, fh, indent=1)

    # contact sheet grouped by cluster, with multi-select batch tagging:
    # tick the shots of one view (click images or checkboxes), pick the
    # screen once, Tag selected -> they save tagged and hide away.
    parts = ["<html><head><meta charset=utf-8><title>Trace inventory</title>",
             "<style>body{background:#111;color:#eee;font-family:sans-serif;margin:0}",
             "#bar{position:sticky;top:0;background:#1c1c1e;padding:10px;z-index:9;border-bottom:1px solid #444}",
             ".c{margin:24px 8px}img{margin:4px;border:3px solid #444;height:340px;cursor:pointer}",
             ".item{display:inline-block;vertical-align:top;text-align:center;font-size:12px}",
             ".item.sel img{border-color:#0a84ff}",
             ".hidden{display:none}.groupline{margin:4px 0;font-size:13px}</style></head><body>",
             "<div id=bar><b>1.</b> tick shots of the same view (click images) ",
             "<b>2.</b> <select id=tagSel></select> or custom: <input id=customTag placeholder='custom label'> ",
             "<button onclick='tagSelected()'>Tag selected + hide</button> ",
             "<button onclick='unhideAll()'>Unhide all</button> ",
             "<button onclick='exportLabels()'>Export labels JSON</button> ",
             "<span id=n></span><div id=groups></div></div>",
             "<script>",
             "window.addEventListener('DOMContentLoaded',()=>{",
             "const BASE=['library','album','playlist','nowplaying','queue',",
             "'lyrics','search','artist','home','stats','settings','other','skip'];",
             "const EXTRA=JSON.parse(localStorage.getItem('traceCustomOpts')||'[]');",
             "const OPTS=BASE.concat(EXTRA);",
             "function refillSel(){document.getElementById('tagSel').replaceChildren(...OPTS.map(o=>new Option(o)));}",
             "const S=JSON.parse(localStorage.getItem('traceLabels')||'{}');",
             "refillSel();",
             "document.querySelectorAll('.item').forEach(el=>{",
             "  const f=el.dataset.f;",
             "  el.querySelector('img').onclick=()=>{el.classList.toggle('sel');el.querySelector('.sel').checked=el.classList.contains('sel');};",
             "  el.querySelector('.sel').onchange=(e)=>el.classList.toggle('sel',e.target.checked);",
             "});",
             "function save(){localStorage.setItem('traceLabels',JSON.stringify(S));render();}",
             "function setL(f,v){S[f]=v;save();}",
             "function tagSelected(){",
             "  let v=document.getElementById('customTag').value.trim();",
             "  if(!v)v=document.getElementById('tagSel').value;",
             "  if(v&&!OPTS.includes(v)){OPTS.push(v);EXTRA.push(v);localStorage.setItem('traceCustomOpts',JSON.stringify(EXTRA));refillSel();}",
             "  document.getElementById('customTag').value='';",
             "  document.querySelectorAll('.item.sel').forEach(el=>{S[el.dataset.f]=v;el.classList.add('hidden');el.classList.remove('sel');el.querySelector('.sel').checked=false;});",
             "  document.querySelectorAll('.item').forEach(el=>{if(S[el.dataset.f])el.classList.add('hidden');});",
             "  save();}",
             "function unhideAll(){document.querySelectorAll('.item.hidden').forEach(el=>el.classList.remove('hidden'));}",
             "function unhideGroup(v){document.querySelectorAll('.item').forEach(el=>{if(S[el.dataset.f]===v)el.classList.remove('hidden');});}",
             "function render(){",
             "  const n=Object.keys(S).length;",
             "  document.getElementById('n').textContent=n+' / '+document.querySelectorAll('.item').length+' tagged';",
             "  const g={};Object.entries(S).forEach(([f,v])=>{(g[v]=g[v]||[]).push(f);});",
             "  const box=document.getElementById('groups');box.replaceChildren();",
             "  Object.entries(g).forEach(([v,fs])=>{const d=document.createElement('div');d.className='groupline';",
             "    d.textContent=v+': '+fs.length+' shots ';const b=document.createElement('button');b.textContent='show';",
             "    b.onclick=()=>unhideGroup(v);d.appendChild(b);box.appendChild(d);});",
             "  document.querySelectorAll('.item').forEach(el=>{if(S[el.dataset.f])el.classList.add('hidden');});}",
             "function exportLabels(){const b=new Blob([JSON.stringify(S,null,1)],{type:'application/json'});",
             "const a=document.createElement('a');a.href=URL.createObjectURL(b);a.download='trace_labels.json';a.click();}",
             "window.tagSelected=tagSelected;window.unhideAll=unhideAll;window.unhideGroup=unhideGroup;window.exportLabels=exportLabels;",
             "render();",
             "});",
             "</script>"]
    for cid, members in enumerate(clist):
        parts.append(f"<div class=c><h2>Cluster {cid} ({len(members)})</h2>")
        for f in members:
            ef = html.escape(f)
            src = html.escape(quote(f))
            parts.append(
                f"<span class=item data-f='{ef}'><img src='thumbs/{src}.jpg' title='{ef}' loading='lazy'><br>{ef}<br>"
                f"<input type=checkbox class=sel></span>")
        parts.append("</div>")
    parts.append("</body></html>")
    with open(os.path.join(out, "contact_sheet.html"), "w") as fh:
        fh.write("\n".join(parts))

    print(f"{len(entries)} images, {len(clist)} clusters:")
    for cid, members in enumerate(clist):
        print(f"  cluster {cid}: {len(members)}x  e.g. {members[0]}")


if __name__ == "__main__":
    main()
