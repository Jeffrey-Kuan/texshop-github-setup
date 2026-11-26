# Paper

A private place for one paper and the files that belong to it. Only people
invited to this repository can see it. Nothing here is published. The paper is `main.tex`, at the top of the
repository. Documents
are compiled in a Codespace, which is VS Code in the browser with TeX Live
already installed, or on request by GitHub itself (see "Compiling one
document on GitHub" below).

**Invited to work on these documents and new to GitHub?** Read
[COLLABORATING.md](COLLABORATING.md).

## Starting

1. On the repository page choose Code > Codespaces > Create codespace on main.
   The first start takes several minutes, because TeX Live is large.
2. Open `main.tex` and save it (Ctrl+S). It compiles, and View LaTeX
   PDF (the icon at the top right) shows the PDF beside the source.

## Adding files

Pictures and `.bib` files go next to `main.tex`. A second document, for
example slides, goes in a folder of its own, for example `talk/`. Uploading works by dragging files
into the file list on the left.

Documents are compiled with LuaLaTeX. To use pdfLaTeX or XeLaTeX instead,
change the number in `latexmkrc`.

## Saving your work

A Codespace is a temporary computer. Work is only safe once it is committed
and pushed: open the Source Control panel on the left, write a short message,
then Commit and Sync. GitHub deletes a Codespace that has not been used for
30 days, together with anything in it that was not pushed.

## Getting the PDF out

Every commit compiles the documents it touched, and GitHub puts each PDF
next to its `.tex` file, so `main.pdf` appears next to `main.tex`.
Click the PDF on github.com to read or download it. Allow about two
minutes after the commit. The commit that adds the PDF is made by
`github-actions[bot]`.

If LaTeX reports errors, the PDF stays as it was. On the Actions tab the
run named after your commit has a red X; open it and click **build** to see
the message and the line number.

Do not commit a PDF of your own over the one GitHub made (for example from
a Codespace): leave the document's PDF to GitHub, so that two versions of
it never clash.

## Compiling one document on GitHub

To compile without committing anything: on the Actions tab choose Build PDF
> Run workflow, type the path of the document, which is
`main.tex`, and run it. When the run has a green check mark, open
it and download `pdf` under Artifacts. The download is as private as the
repository. To recompile every document and refresh all the PDFs, choose
Build on commit > Run workflow instead.

Style files (`.sty`) that several documents share go in the folder `styles`
at the top of the repository; this build and the Codespace find them there.
It holds the packages for tagged, accessible PDFs; `styles/README.md` lists
them, and `main.tex` loads them.

From TeXShop on a Mac, the engine `GitHub-PDF` does all of this with the
Typeset button: it pushes the document, waits for the build that the push
starts, downloads the PDF and opens it.

## Writing with someone else

- At the same time: install the Live Share extension in the Codespace, start
  a session and send them the link. The session lasts while your Codespace is
  open.
- At different times: invite them under Settings > Collaborators. Each
  person opens their own Codespace, and commits and pushes.

## Cost

A Codespace counts against your GitHub Codespaces allowance while it is
running (60 hours a month on the smallest machine with a free account) and
stops by itself after 30 minutes without activity.
