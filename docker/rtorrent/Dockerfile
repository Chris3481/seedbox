FROM debian:13 AS build

ARG RTORRENT_VERSION=0.16.33
ARG LIBTORRENT_SHA256=b3a48c4aab26ac92c612fe296d70f30a6d805ff8c9f6757bfe4e63fbbd5ed1d5
ARG RTORRENT_SHA256=2ca0b3472d9de1d1f562787f2242a8803c3e767c37fc675919bbdfa0acd82b24

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        build-essential \
        ca-certificates \
        curl \
        libcurl4-openssl-dev \
        libncurses-dev \
        libssl-dev \
        pkg-config \
        zlib1g-dev

WORKDIR /build

RUN url="https://github.com/rakshasa/rtorrent/releases/download/v${RTORRENT_VERSION}" && \
    curl -fsSLO "$url/libtorrent-${RTORRENT_VERSION}.tar.gz" && \
    curl -fsSLO "$url/rtorrent-${RTORRENT_VERSION}.tar.gz" && \
    echo "$LIBTORRENT_SHA256  libtorrent-${RTORRENT_VERSION}.tar.gz" | sha256sum -c && \
    echo "$RTORRENT_SHA256  rtorrent-${RTORRENT_VERSION}.tar.gz" | sha256sum -c && \
    tar xzf "libtorrent-${RTORRENT_VERSION}.tar.gz" && \
    tar xzf "rtorrent-${RTORRENT_VERSION}.tar.gz"

RUN cd "libtorrent-${RTORRENT_VERSION}" && \
    ./configure --prefix=/usr/local --disable-debug && \
    make -j"$(nproc)" && \
    make install && \
    make DESTDIR=/out install

RUN cd "rtorrent-${RTORRENT_VERSION}" && \
    PKG_CONFIG_PATH=/usr/local/lib/pkgconfig ./configure --prefix=/usr/local --disable-debug --with-xmlrpc-tinyxml2 && \
    make -j"$(nproc)" && \
    make DESTDIR=/out install

RUN rm -rf /out/usr/local/include /out/usr/local/lib/pkgconfig /out/usr/local/lib/*.a /out/usr/local/lib/*.la && \
    strip /out/usr/local/bin/rtorrent /out/usr/local/lib/libtorrent.so.*.*.*


FROM debian:13

ARG USERNAME=rtorrent
ARG USER_UID=1000
ARG USER_GID=1000

RUN groupadd --gid $USER_GID $USERNAME && \
    useradd --uid $USER_UID --gid $USER_GID --groups root $USERNAME

RUN apt-get update && \
        apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        libcurl4t64 \
        libncursesw6 \
        lsof \
        net-tools \
        zlib1g \
        && rm -rf /var/lib/apt/lists/*

COPY --from=build /out/usr/local /usr/local
RUN ldconfig

RUN mkdir "/srv/rtorrent" \
     && mkdir "/srv/rtorrent/download" \
     && mkdir "/srv/rtorrent/log"

COPY .rtorrent.rc /srv/rtorrent/.rtorrent.rc
COPY start.sh /srv/rtorrent/start.sh

RUN chown -R $USER_UID:$USER_GID /srv/rtorrent \
    && chmod +x /srv/rtorrent/start.sh

USER $USERNAME

CMD ["/srv/rtorrent/start.sh"]
