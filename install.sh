#!/bin/sh
set -eu

install_dockertex() {
    for dependency in bash curl; do
        if ! command -v "$dependency" >/dev/null 2>&1; then
            printf 'DockerTeX installation requires %s.\n' "$dependency" >&2
            return 1
        fi
    done

    bin_dir="$HOME/.dockertex/bin"
    mkdir -p "$bin_dir"
    for name in pdflatex_auto xelatex_auto lualatex_auto clear_latex; do
        path="$bin_dir/$name"
        if [ -e "$path" ] || [ -L "$path" ]; then
            if [ "$(readlink "$path" 2>/dev/null || true)" != dockertex.sh ]; then
                printf 'A file already exists at %s. Move it before installing DockerTeX.\n' "$path" >&2
                return 1
            fi
        fi
    done

    staged_file=$(mktemp "$bin_dir/.install.XXXXXX")
    trap 'rm -f "$staged_file"' EXIT
    trap 'exit 1' HUP INT TERM
    curl -fsSL https://raw.githubusercontent.com/eshteharipour/dockertex/main/dockertex.sh -o "$staged_file"
    if [ ! -s "$staged_file" ]; then
        printf 'The DockerTeX download was empty.\n' >&2
        return 1
    fi
    bash -n "$staged_file"
    chmod 755 "$staged_file"
    if [ -d "$bin_dir/dockertex.sh" ]; then
        printf 'A directory already exists at %s/dockertex.sh.\n' "$bin_dir" >&2
        return 1
    fi
    mv -f "$staged_file" "$bin_dir/dockertex.sh"

    for name in pdflatex_auto xelatex_auto lualatex_auto clear_latex; do
        if [ ! -L "$bin_dir/$name" ]; then
            ln -s dockertex.sh "$bin_dir/$name"
        fi
    done

    printf 'Installed DockerTeX commands in %s.\n' "$bin_dir"
    case ":$PATH:" in
        *":$bin_dir:"*) ;;
        *)
            printf '%s\n' 'Add DockerTeX to PATH in your shell or its startup file:' \
                '  Bash/Zsh: export PATH="$HOME/.dockertex/bin:$PATH"' \
                '  Fish:     fish_add_path "$HOME/.dockertex/bin"'
            ;;
    esac
}

install_dockertex
