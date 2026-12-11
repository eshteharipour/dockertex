#!/usr/bin/env bash
set -euo pipefail

cache_dir=/var/cache/dockertex

cache_fingerprint() (
    cd "$TEXMFHOME" || exit
    find . \( -type f -o -type l \) -print0 | sort -z | xargs -0r sha256sum | sha256sum | cut -d ' ' -f 1
)

save_cache_state() {
    local fingerprint staged_state
    fingerprint=$(cache_fingerprint) || return
    staged_state=$(mktemp "$cache_dir/state.XXXXXX") || return
    printf '%s %s\n' "$image_version" "$fingerprint" > "$staged_state" &&
        mv -fT "$staged_state" "$cache_dir/state"
}

if mountpoint -q "$cache_dir"; then
    # Hold the lock until the build exits so another container cannot reset a tree in use.
    exec 9>"$cache_dir/lock"
    flock 9
    export TEXMFHOME="$cache_dir/texmf"
    image_version=$(cat /usr/local/share/dockertex-cache-version)
    if [[ ! -d "$TEXMFHOME" || -L "$TEXMFHOME" || ! -f "$cache_dir/state" ]] ||
        ! fingerprint=$(cache_fingerprint) ||
        [[ "$(< "$cache_dir/state")" != "$image_version $fingerprint" ]]; then
        if [[ -e "$cache_dir/state" || -e "$TEXMFHOME" ]]; then
            printf 'DockerTeX: resetting the downloaded-package cache.\n' >&2
        fi
        rm -rf -- "$TEXMFHOME"
        mkdir -- "$TEXMFHOME"
        save_cache_state
    fi
fi

if [[ "${1:-}" != dockertex-compile ]]; then
    exec "$@"
fi
shift
compiler="$1"
flag="$2"
shift 2

status=0
for file in "$@"; do
    printf '==> Building %s with %s + latexmk\n' "$file" "$compiler"
    if latexmk "$flag" -interaction=nonstopmode -halt-on-error "$file"; then
        continue
    fi

    # TeX Live ships the Lua file in the tex tree, outside the launcher's script search path.
    if [[ -v image_version ]] && package_helper=$(kpsewhich texlive-pkgassist.lua) &&
        texlua "$package_helper" --engine "$compiler" --tree user "$file"; then
        save_cache_state
    else
        # Packages requiring the system tree can still be fetched for this container.
        texliveonfly --compiler="$compiler" --terminal_only \
            --arguments="-interaction=nonstopmode -halt-on-error" "$file" || true
    fi
    latexmk "$flag" -g -interaction=nonstopmode -halt-on-error "$file" || status=$?
done
exit "$status"
