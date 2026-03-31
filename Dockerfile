# syntax=docker/dockerfile:1.7

FROM rust:1.85-bookworm AS builder
WORKDIR /src

COPY . .
RUN cargo build --release --locked -p librefang-cli --bin librefang

FROM debian:bookworm-slim AS runtime
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates tini \
    && rm -rf /var/lib/apt/lists/*

RUN useradd --create-home --uid 10001 --shell /usr/sbin/nologin librefang

ENV LIBREFANG_HOME=/home/librefang/.librefang
ENV RUST_LOG=info

WORKDIR /home/librefang
COPY --from=builder /src/target/release/librefang /usr/local/bin/librefang
RUN mkdir -p "$LIBREFANG_HOME" && chown -R librefang:librefang /home/librefang

USER librefang
EXPOSE 4545

ENTRYPOINT ["/usr/bin/tini", "--"]
CMD ["librefang", "start", "--foreground"]
