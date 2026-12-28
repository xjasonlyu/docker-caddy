FROM --platform=$BUILDPLATFORM golang:alpine AS builder

# Configures xcaddy to not clean up post-build (unnecessary in a container)
ENV XCADDY_SKIP_CLEANUP=1

RUN apk add --no-cache git libcap \
    && go install github.com/caddyserver/xcaddy/cmd/xcaddy@latest

ARG CADDY_VERSION
ARG TARGETOS TARGETARCH TARGETVARIANT

RUN GOOS=$TARGETOS GOARCH=$TARGETARCH GOARM=${TARGETVARIANT#v} \
        xcaddy build \
        --output /usr/bin/caddy \
        --with github.com/mholt/caddy-webdav \
        --with github.com/caddy-dns/cloudflare \
    && setcap cap_net_bind_service=+p /usr/bin/caddy

FROM caddy:2.11.9
LABEL org.opencontainers.image.source="https://github.com/xjasonlyu/docker-caddy"

COPY --from=builder /usr/bin/caddy /usr/bin/caddy
