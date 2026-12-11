#!/usr/bin/env bash

clear_latex() {
    local volumes volume
    local cache_volumes=()
    volumes=$(docker volume ls --format '{{.Name}}') || return
    while IFS= read -r volume; do
        case "$volume" in
            dockertex-package-cache|texlive-system-cache|texlive-user-cache|texlive-var-cache)
                cache_volumes+=("$volume")
                ;;
        esac
    done <<< "$volumes"
    if [[ ${#cache_volumes[@]} -gt 0 ]]; then
        docker volume rm "${cache_volumes[@]}"
    fi
}

run_latex_build() (
    local compiler="$1"
    shift
    local latexmk_flag
    case "$compiler" in
        pdflatex) latexmk_flag=-pdf ;;
        xelatex)  latexmk_flag=-xelatex ;;
        lualatex) latexmk_flag=-lualatex ;;
        *) printf 'Unknown LaTeX engine: %s\n' "$compiler" >&2; return 2 ;;
    esac

    local files=() file
    if [[ $# -eq 0 ]]; then
        shopt -s nullglob
        set -- *.tex
    fi
    if [[ $# -eq 0 ]]; then
        printf 'No .tex files found in %s\n' "$PWD" >&2
        return 1
    fi

    for file in "$@"; do
        # The container sees the project at /data, so pass paths relative to it.
        file="${file#"$PWD"/}"
        if [[ "$file" != *.tex ]]; then
            file+=".tex"
        fi
        if [[ "$file" == /* || ! -f "$file" ]]; then
            printf 'TeX file not found in the current project: %s\n' "$file" >&2
            return 1
        fi
        files+=("./${file#./}")
    done

    local image="${DOCKERTEX_IMAGE:-ghcr.io/eshteharipour/dockertex:latest}"
    docker run --rm \
        --volume "$PWD:/data" \
        --volume dockertex-package-cache:/var/cache/dockertex \
        --workdir /data \
        "$image" dockertex-compile "$compiler" "$latexmk_flag" "${files[@]}"
)

pdflatex_auto() {
    run_latex_build pdflatex "$@"
}

xelatex_auto() {
    run_latex_build xelatex "$@"
}

lualatex_auto() {
    run_latex_build lualatex "$@"
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    command_name="${0##*/}"
    if [[ "$command_name" == dockertex.sh ]]; then
        command_name="${1:-}"
        if [[ $# -gt 0 ]]; then
            shift
        fi
    fi
    case "$command_name" in
        pdflatex_auto|xelatex_auto|lualatex_auto|clear_latex) "$command_name" "$@" ;;
        *) printf 'Usage: bash dockertex.sh {pdflatex_auto|xelatex_auto|lualatex_auto|clear_latex} [file.tex ...]\n' >&2; exit 2 ;;
    esac
fi
