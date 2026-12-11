# DockerTeX

Build LaTeX papers, homework, and CVs with a ready-to-use TeX Live image.
DockerTeX gives you the same LaTeX tools across Linux, macOS, and WSL without
setting up TeX Live or its fonts on each machine.

## Install

Install and start Docker, then run:

```sh
curl -fsSL https://github.com/eshteharipour/dockertex/raw/main/install.sh | sh
```

The commands live in `~/.dockertex/bin`. Add it to your PATH in the current
shell, or put the line in your shell startup file to keep it:

```sh
export PATH="$HOME/.dockertex/bin:$PATH"
```

For Fish, use `fish_add_path "$HOME/.dockertex/bin"`.

## Build

From your LaTeX project's directory, choose the engine your template expects:

```sh
pdflatex_auto paper.tex appendix.tex
xelatex_auto cv.tex
lualatex_auto homework
```

Pass one or more files, or run a command with no arguments to build every
`*.tex` file in the current directory. For a project with included chapters,
pass its main file. PDFs and auxiliary files appear alongside your project.

The image includes common ACM, IEEE, Springer LNCS, and Elsevier classes,
ModernCV, the `exam` class, BibTeX, Biber, minted, and fonts such as Libertinus,
Noto, and Vazirmatn. Keep any venue-specific template files with your project.
Docker downloads the image on first use. DockerTeX fetches missing TeX Live
packages from CTAN and caches the ones that can be installed in the user tree.

To update the image, run `docker pull ghcr.io/eshteharipour/dockertex:latest`.
DockerTeX resets a damaged package cache or a cache from a different image.
Run the installer again to update the shell commands.
