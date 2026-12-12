# DockerTeX

Build LaTeX papers, homework, and CVs with a ready-to-use TeX Live image.
DockerTeX gives you the same LaTeX tools across Linux, macOS, and WSL without
setting up TeX Live or its fonts on each machine.

## Install

DockerTeX needs Bash and a running Docker daemon. Run `docker info` to check that
your shell can reach Docker.

### Check for an existing installation

~~~sh
command -v pdflatex_auto || test -x "$HOME/.dockertex/bin/pdflatex_auto"
~~~

The second check finds the installed command when `~/.dockertex/bin` is missing
from `PATH`. If both checks fail, install DockerTeX with curl.

~~~sh
curl -fsSL https://github.com/eshteharipour/dockertex/raw/main/install.sh | sh
~~~

### Add the commands to your shell

Run this in your current shell or add it to your Bash or Zsh startup file.

~~~sh
export PATH="$HOME/.dockertex/bin:$PATH"
~~~

For Fish, use `fish_add_path "$HOME/.dockertex/bin"`. You can also call any
installed command by its full path, such as `"$HOME/.dockertex/bin/pdflatex_auto"`.

## Build a project

### Choose an engine

Check the project's README, build scripts, `.latexmkrc`, or `% !TeX program = ...`
directive for the expected engine.

| Command | When to use it |
| --- | --- |
| `pdflatex_auto` | The project calls for pdfLaTeX, or a typical LaTeX template leaves the engine unspecified. |
| `xelatex_auto` | The project calls for XeLaTeX or uses XePersian. |
| `lualatex_auto` | The project calls for LuaLaTeX or uses LuaTeX-specific packages. |

Both XeLaTeX and LuaLaTeX support `fontspec` and `unicode-math`. Follow the
template's engine choice where specified.

### Compile the main file

Run the command from the project's build directory. DockerTeX mounts that
directory at `/data` in the container so relative paths to figures,
bibliographies, and included files resolve.

~~~sh
cd "/path/to/latex-project" && pdflatex_auto "main.tex"
~~~

Pass the main file, typically the one with `\documentclass` and
`\begin{document}`. Pass multiple files for independent documents. Calling a
build command without arguments builds every `*.tex` file in the current
directory.

With a DockerTeX checkout, you can invoke the launcher directly from your LaTeX
project's directory.

~~~sh
bash /path/to/dockertex/dockertex.sh xelatex_auto cv.tex
~~~

### Find the output

DockerTeX uses `latexmk` for repeated LaTeX passes and runs BibTeX or Biber as
needed. The PDF and auxiliary files appear in the project or its configured
output directory. A failed build returns a nonzero exit status. Check the
compiler output and the document's `.log` file for details.

## Image and package cache

Docker downloads `ghcr.io/eshteharipour/dockertex:latest` on first use. The image
includes common ACM, IEEE, Springer LNCS, and Elsevier classes, ModernCV, the
`exam` class, BibTeX, Biber, minted, and fonts such as Libertinus, Noto, and
Vazirmatn. Keep any venue-specific template files with your project.

DockerTeX fetches missing packages from CTAN and caches the ones that can be
installed in the user tree. It resets the cache if it is damaged or comes from
a different image. Run `clear_latex` to manually remove the package cache and
any legacy DockerTeX cache volumes.

To update the image, run `docker pull ghcr.io/eshteharipour/dockertex:latest`.
Run the installer again to update the shell commands. Set `DOCKERTEX_IMAGE` on
the build command to choose a compatible image tag, digest, or local build.

## How it works

| File | Role |
| --- | --- |
| [`install.sh`](install.sh) | Downloads the launcher and installs its command links in `~/.dockertex/bin`. |
| [`dockertex.sh`](dockertex.sh) | Selects the engine, checks the input files, and runs Docker with the project and cache mounted. |
| [`Dockerfile`](Dockerfile) | Defines the TeX Live image and its bundled packages, fonts, and tools. |
| [`docker-entrypoint.sh`](docker-entrypoint.sh) | Checks the package cache and builds inside the container with `latexmk`. |
