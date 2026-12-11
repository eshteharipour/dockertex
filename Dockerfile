FROM texlive/texlive:latest-small

RUN apt-get update && apt-get install -y --no-install-recommends \
    fontconfig \
    fonts-liberation \
    fonts-dejavu \
    fonts-crosextra-caladea \
    fonts-crosextra-carlito \
    fonts-freefont-ttf \
    fonts-lato \
    fonts-linuxlibertine \
    fonts-noto-core \
    fonts-noto-cjk \
    fonts-roboto \
    ghostscript \
    inkscape \
    libfile-homedir-perl \
    libyaml-tiny-perl \
    make \
    poppler-utils \
    python3 \
    python-is-python3 \
    python3-pygments \
    unzip \
    wget \
    && rm -rf /var/lib/apt/lists/*

# Keep the engines, publication classes, and bibliography tools in one TeX Live tree.
RUN tlmgr option docfiles 0 && tlmgr option srcfiles 0 \
    && tlmgr update --self \
    && tlmgr install \
    xetex luatex luaotfload fontspec unicode-math xunicode \
    latexmk latexindent texliveonfly texlive-pkgassist bibtex biber biblatex natbib cite \
    collection-bibtexextra biblatex-apa biblatex-ieee biblatex-chicago csquotes \
    acmart ieeetran llncs elsarticle moderncv exam beamer minted \
    collection-fontsrecommended cm-super libertine inconsolata libertinus \
    libertinus-type1 libertinus-otf libertinus-fonts newtx stix2-otf tex-gyre-math sourcesans \
    roboto ly1 fontawesome5 fontawesome6 academicons \
    geometry graphics xcolor hyperref fancyhdr titlesec enumitem \
    microtype amsmath mathtools amsfonts amscls tools cleveref thmtools \
    setspace parskip ragged2e etoolbox xifthen ifmtarg xargs adjustbox \
    listings tcolorbox pgf pgfplots circuitikz tikz-cd standalone \
    environ trimspaces pdfcol tikzfill needspace preprint oberdiek zref \
    booktabs multirow caption siunitx algorithms algorithmicx algorithm2e \
    svg pdfpages pdfx xurl orcidlink comment hyperxmp totpages \
    ncctools marvosym cancel physics xepersian bidi xecjk \
    && tlmgr path add

# Register the TeX Live fonts and the extra fonts used by existing templates.
RUN wget -O /tmp/vazirmatn.zip https://github.com/rastikerdar/vazirmatn/releases/download/v33.003/vazirmatn-v33.003.zip \
    && unzip -q /tmp/vazirmatn.zip -d /usr/local/share/fonts/vazirmatn \
    && wget -O /tmp/sourcesanspro.zip https://github.com/adobe-fonts/source-sans/releases/download/3.006R/source-sans-pro-3.006R.zip \
    && unzip -q /tmp/sourcesanspro.zip -d /usr/local/share/fonts/sourcesanspro \
    && rm /tmp/vazirmatn.zip /tmp/sourcesanspro.zip \
    && tex_fonts="$(kpsewhich -var-value=TEXMFDIST)/fonts" \
    && ln -s "$tex_fonts/opentype" /usr/local/share/fonts/texlive-opentype \
    && ln -s "$tex_fonts/truetype" /usr/local/share/fonts/texlive-truetype \
    && fc-cache -f

WORKDIR /data
COPY --chmod=755 docker-entrypoint.sh /usr/local/bin/dockertex-entrypoint
RUN cat /proc/sys/kernel/random/uuid > /usr/local/share/dockertex-cache-version
ENTRYPOINT ["/usr/local/bin/dockertex-entrypoint"]
CMD ["bash"]
