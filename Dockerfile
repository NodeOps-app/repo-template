# syntax=docker/dockerfile:1.7
# Go-flavoured Dockerfile. Delete on TS-only projects.
# No alpine: musl + DNS issues.

ARG GO_VERSION=1.23.4

FROM golang:${GO_VERSION}-bookworm AS builder
WORKDIR /src

ENV CGO_ENABLED=0 \
    GOFLAGS=-trimpath

COPY go.mod go.sum ./
RUN --mount=type=cache,target=/go/pkg/mod \
    --mount=type=cache,target=/root/.cache/go-build \
    go mod download

COPY . .
RUN --mount=type=cache,target=/go/pkg/mod \
    --mount=type=cache,target=/root/.cache/go-build \
    go build \
      -ldflags="-s -w -extldflags '-static'" \
      -o /out/app \
      ./...

FROM gcr.io/distroless/static-debian12:nonroot
COPY --from=builder /out/app /app
USER nonroot:nonroot
ENTRYPOINT ["/app"]
