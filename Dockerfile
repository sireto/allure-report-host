FROM rust:1.93.0-bookworm AS builder

WORKDIR /app

COPY api/Cargo.toml api/Cargo.toml
COPY api/Cargo.lock api/Cargo.lock

# Copy the source and static assets (needed at compile time for include_str!)
COPY api/src api/src
COPY api/static api/static
RUN cd api && cargo build --release

# Runtime Stage
# Allure 3.33+ requires Node >= 22.18; Debian bookworm's apt nodejs is Node 18,
# on which the awesome plugin silently fails to write index.html.
FROM node:22-bookworm-slim

# Pin allure so image rebuilds can't silently pull an incompatible release.
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    && npm install -g allure@3.33.0 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY --from=builder /app/api/target/release/api /app/api
COPY scripts/ /app/scripts/
COPY api/static/ /app/static/

RUN chmod +x /app/scripts/*.sh

EXPOSE 8080

CMD ["/app/api"]