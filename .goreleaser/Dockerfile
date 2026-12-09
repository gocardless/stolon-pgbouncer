# Used by goreleaser (dockers_v2): the binary is built by goreleaser and placed
# at $TARGETPLATFORM/stolon-pgbouncer in the build context. For local builds
# use the Dockerfile in the repository root instead.
FROM ubuntu:resolute-20261123 AS base
ENV DEBIAN_FRONTEND=noninteractive

# PgBouncer and the Postgres 14 client, installed by a script shared between
# our Dockerfiles. See docker/install-postgres-deps.sh.
COPY docker/install-postgres-deps.sh /tmp/install-postgres-deps.sh
RUN /tmp/install-postgres-deps.sh && rm /tmp/install-postgres-deps.sh

FROM base AS release
ARG TARGETPLATFORM
COPY $TARGETPLATFORM/stolon-pgbouncer /usr/local/bin/stolon-pgbouncer
USER postgres
ENTRYPOINT ["/usr/local/bin/stolon-pgbouncer"]
