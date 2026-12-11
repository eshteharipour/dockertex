clear_latex() {
    docker volume rm texlive-system-cache texlive-user-cache texlive-var-cache
}

# Universal build helper: handles compiler selection, bibtex, and missing packages
run_latex_build() {
    local compiler="$1"
    shift

    # Map compiler to the proper latexmk target flag
    local latexmk_flag="-pdf"
    case "$compiler" in
        pdflatex) latexmk_flag="-pdf" ;;
        xelatex)  latexmk_flag="-xelatex" ;;
        lualatex) latexmk_flag="-lualatex" ;;
    esac

    local files=()

    # Collect all .tex files passed as arguments
    for arg in "$@"; do
        if [[ "$arg" == *.tex ]]; then
            files+=("$arg")
        elif [[ -f "${arg}.tex" ]]; then
            files+=("${arg}.tex")
        fi
    done

    # If no files passed, auto-detect .tex files in current directory
    if [ ${#files[@]} -eq 0 ]; then
        local detected=( *.tex )
        if [ -e "${detected[0]}" ]; then
            files=("${detected[@]}")
            echo "==> Auto-detected: ${files[*]}"
        else
            echo "Error: No .tex files found in $(pwd)"
            return 1
        fi
    fi

    # Process each file
    for file in "${files[@]}"; do
        echo "=================================================="
        echo "==> Building: $file using $compiler + latexmk"
        echo "=================================================="

        docker run --rm \
            -v "$(pwd):/data" \
            -v texlive-system-cache:/usr/local/texlive \
            -v texlive-user-cache:/root/.texlive \
            -v texlive-var-cache:/var/lib/texmf \
            -w /data \
            texlive-custom \
            bash -c "
                # 1. Download missing CTAN packages dynamically
                texliveonfly --compiler=${compiler} '$file'

                # 2. Automatically resolve bibtex/biber and converge references
                latexmk ${latexmk_flag} -g -interaction=nonstopmode '$file'
            "
    done
}

pdflatex_auto() {
    run_latex_build pdflatex "$@"
}

xelatex_auto() {
    run_latex_build xelatex "$@"
}

lualatex_auto() {
    run_latex_build lualatex "$@"
}
