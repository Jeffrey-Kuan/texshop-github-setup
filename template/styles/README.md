# Shared style files

Packages that any document in this repository can load with `\usepackage`.
The GitHub build and the Codespace both look in this folder.

| File | What it is for |
|---|---|
| `TailorSwiftBot_Nov_2026.sty` | Tagged, accessible PDFs: headings at the right levels (title H1, sections H2, theorem heads below them), math commands that carry MathML intent (`\xmabs`, `\xmunits`, `\xmcompose`, ...), fill-in blanks, and `tabularray` tables (`tblr`) tagged as tables with header rows (`rowhead`) and header columns (`xmcolhead`). The comments at the top of the file describe every command. |

`main.tex` loads it.

The file is a copy from https://github.com/Jeffrey-Kuan/ximera-sandbox
(folder `TailorSwiftBot_Nov_2026/`). When it changes there, copy it here
again.

A tagged PDF needs LuaLaTeX and a first line of this form, before
`\documentclass`:

    \DocumentMetadata{lang=en, pdfversion=2.0, pdfstandard=UA-2, testphase=latest, tagging-setup={math/setup=mathml-SE}}

It also needs LaTeX release 2026-11-01 or later, which the GitHub build and
the Codespace have (TeX Live 2026). An older TeX on your own computer may
give wrong heading levels or errors.
