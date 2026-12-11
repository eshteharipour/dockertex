FROM texlive/texlive:latest-small

# Only install non-TeX OS utilities and system packages via apt
RUN apt-get update && apt-get install -y --no-install-recommends \
    fonts-liberation \
    fonts-dejavu \
    fonts-freefont-ttf \
    fonts-noto-core \
    wget \
    unzip \
    fontconfig \
    && rm -rf /var/lib/apt/lists/*

# Install all TeX Live packages and fonts through native tlmgr
RUN tlmgr update --self && \
    tlmgr install \
    xetex luatex fontspec xunicode geometry graphics xcolor hyperref fancyhdr titlesec \
    enumitem amsmath unicode-math texliveonfly latex-bin psnfss tools oberdiek \
    microtype sourcesans ly1 fontawesome5 fontawesome6 roboto etoolbox xifthen \
    ifmtarg setspace parskip ragged2e xepersian bidi zref catchfile tcolorbox pgf \
    environ trimspaces pdfcol tikzfill needspace \
    preprint courier times helvetic collection-fontsrecommended \
    algorithms caption booktabs multirow \
    latexmk bibtex biber natbib cite biblatex logreq \
    collection-bibtexextra

# Download and install 'Vazirmatn' font (Fixed Version 33.003)
RUN wget https://github.com/rastikerdar/vazirmatn/releases/download/v33.003/vazirmatn-v33.003.zip -O vazirmatn.zip \
    && unzip vazirmatn.zip -d /usr/local/share/fonts/vazirmatn \
    && rm vazirmatn.zip \
    && fc-cache -fv

# Download and install legacy 'Source Sans Pro' font (Version 3.006R)
RUN wget https://github.com/adobe-fonts/source-sans-pro/releases/download/3.006R/source-sans-pro-3.006R.zip -O sourcesanspro.zip \
    && unzip sourcesanspro.zip -d /usr/local/share/fonts/sourcesanspro \
    && rm sourcesanspro.zip \
    && fc-cache -fv

# Initialize the package system
RUN tlmgr path add
