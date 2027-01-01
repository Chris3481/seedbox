FROM alpine:3.25

ARG USERNAME=rtorrent
ARG USER_UID=1000
ARG USER_GID=1000

RUN apk add --no-cache bash curl rtorrent

RUN addgroup -g $USER_GID $USERNAME && \
    adduser -D -u $USER_UID -G $USERNAME $USERNAME

RUN mkdir -p /srv/rtorrent/download /srv/rtorrent/log

COPY .rtorrent.rc /srv/rtorrent/.rtorrent.rc
COPY start.sh /srv/rtorrent/start.sh

RUN chown -R $USER_UID:$USER_GID /srv/rtorrent \
    && chmod +x /srv/rtorrent/start.sh

USER $USERNAME

CMD ["/srv/rtorrent/start.sh"]
