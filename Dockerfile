FROM rocker/r2u:noble@sha256:cf1c8151046db092ec3d4c45bdc67488f0221263f9e857390f367a41b20c953c AS build-tools

RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential ca-certificates ccache clang clang-format clang-tidy clang-tools clangd \
        cmake gdb git libboost-program-options-dev libfmt-dev libhwloc-dev libtbb-dev \
        linux-tools-generic lld ninja-build pkg-config unzip wget xz-utils zlib1g-dev \
    && rm -rf /var/lib/apt/lists/* \
    && ln -s /usr/lib/linux-tools/*/perf /usr/local/bin/perf

# Install the profiler for the image architecture.
RUN set -eu; \
    case "$(uname -m)" in \
        x86_64) checksum=61875daad67888798690dea3cb2748279df6ac299c5c6a857d67eed7642473d9 ;; \
        aarch64) checksum=aa465162b62830168775b7ff4804bc35049436dcbc29bb3d1ea9f580380ea06a ;; \
        *) exit 1 ;; \
    esac; \
    archive="samply-$(uname -m)-unknown-linux-gnu"; \
    wget -q "https://github.com/mstange/samply/releases/download/samply-v0.13.1/${archive}.tar.xz" -O /tmp/samply.tar.xz; \
    echo "$checksum  /tmp/samply.tar.xz" | sha256sum -c -; \
    tar -xJf /tmp/samply.tar.xz -C /usr/local/bin --strip-components=1 "$archive/samply"; \
    rm /tmp/samply.tar.xz

WORKDIR /workspace
CMD ["bash"]

FROM build-tools AS dev

# r2u supplies binary CRAN packages for Ubuntu.
RUN apt-get update && apt-get install -y --no-install-recommends \
        latexmk texlive-full python3-jinja2 python3-pandas \
        r-cran-cowplot r-cran-data.table r-cran-dbi r-cran-dotenv r-cran-dplyr \
        r-cran-ggbreak r-cran-ggforce r-cran-ggpattern r-cran-ggplot2 r-cran-ggthemes \
        r-cran-janitor r-cran-jsonlite r-cran-kableextra r-cran-languageserver r-cran-lubridate \
        r-cran-paletteer r-cran-patchwork r-cran-polychrome r-cran-ragg r-cran-rcolorbrewer \
        r-cran-readr r-cran-rpostgres r-cran-scales r-cran-showtext r-cran-stringr \
        r-cran-svglite r-cran-tidyr r-cran-tidyverse r-cran-tikzdevice r-cran-viridis r-cran-zoo \
    && rm -rf /var/lib/apt/lists/*

# r2u's system package installer needs root or D-Bus. Use regular R libraries
# when running the shell as the owner of the checkout.
RUN sed -i 's/^suppressMessages(bspm::enable())$/if (identical(Sys.info()[["effective_user"]], "root")) &/' \
        /etc/R/Rprofile.site
