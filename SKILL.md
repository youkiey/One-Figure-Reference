---
name: paper-route-map
description: >-
  Turn a scientific paper PDF into a polished visual route map: a readable local
  HTML summary plus an automatically cropped compact PNG. Use when a user asks
  to summarize a paper's research logic, evidence chain, mechanism, key findings,
  visual literature map, or Chinese paper interpretation from a PDF.
---

# Paper Route Map

## Overview

Create a concise evidence-led route map instead of a dense linear summary. Deliver
the compact PNG first, the editable HTML second, and one sentence stating the core conclusion.

## Dependencies

- `pdf`: Render and visually inspect PDF pages when layout, figures, or captions matter.
- `nature-reader`: Use for figure-aware, source-grounded reading when the paper needs deep interpretation.

## Quick Start

For a provided PDF, create `<topic>_route_map.html` and `<topic>_route_map_compact.png`
in the working directory. Run the renderer after writing the HTML:

```powershell
& "<skill-dir>\scripts\export-html-route-map-to-compact-png.ps1" `
  -HtmlPath "C:\path\to\topic_route_map.html" `
  -OutputPath "C:\path\to\topic_route_map_compact.png"
```

## Utility Scripts

`scripts/export-html-route-map-to-compact-png.ps1` renders an HTML route map with Chrome
or Edge, detects the background, crops empty margins, and prints the final PNG dimensions.
Use `-ViewportWidth` or `-ViewportHeight` only when the default framing is unsuitable.

## Workflow

1. Read title, abstract, significance statement, results headings, figure captions, discussion,
   and model figure. Read methods only where evidence strength is unclear.
2. Distill the argument into: problem, discovery entry, functional validation, mechanism,
   upstream driver, final model, and three take-home conclusions.
3. Build the HTML with the structure and visual rules in
   `references/visual-route-map-style.md`. Start from `assets/route-map-template.html` when useful.
4. Keep the first row as a one-line causal flow. Use four to six evidence modules below it and
   end with three conclusions. Prefer short, specific claims over an exhaustive methods list.
5. Export the PNG with the utility script and verify that it exists, has nonzero dimensions,
   and is visually legible. Use the HTML as the fallback if export fails.
6. Reply with the PNG link first, the HTML link second, the map structure, and a one-sentence conclusion.

## Common Mistakes

- Do not default to a crowded Mermaid mindmap for complex mechanism papers.
- Do not place unverified inference on the same footing as a figure-supported claim.
- Do not publish a route map or its source PDF without explicit permission, especially for unpublished work.
