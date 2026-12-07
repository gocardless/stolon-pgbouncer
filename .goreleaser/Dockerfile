# Used by goreleaser (dockers_v2): the binary is built by goreleaser and placed
# at $TARGETPLATFORM/stolon-pgbouncer in the build context. For local builds
# use the Dockerfile in the repository root instead.
FROM ghcr.io/gocardless/stolon-pgbouncer-base:2026120701
ARG TARGETPLATFORM
COPY $TARGETPLATFORM/stolon-pgbouncer /usr/local/bin/stolon-pgbouncer
USER postgres
ENTRYPOINT ["/usr/local/bin/stolon-pgbouncer"]
