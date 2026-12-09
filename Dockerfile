################################################################################
# build
################################################################################

FROM golang:1.27 AS build
COPY . /go/src/github.com/gocardless/stolon-pgbouncer
WORKDIR /go/src/github.com/gocardless/stolon-pgbouncer

# If we're running goreleaser, then our binary will already be copied into our
# work directory. Otherwise we should generate it with make.
RUN set -x \
      && \
      if [ ! -f stolon-pgbouncer ]; then \
        make bin/stolon-pgbouncer; \
        mv -v bin/stolon-pgbouncer stolon-pgbouncer; \
      fi

################################################################################
# base
################################################################################

FROM ubuntu:resolute-20261123 AS base
ENV DEBIAN_FRONTEND=noninteractive

# PgBouncer and the Postgres 14 client, installed by a script shared between
# our Dockerfiles. See docker/install-postgres-deps.sh.
COPY docker/install-postgres-deps.sh /tmp/install-postgres-deps.sh
RUN /tmp/install-postgres-deps.sh && rm /tmp/install-postgres-deps.sh

################################################################################
# release
################################################################################

FROM base AS release
COPY --from=build /go/src/github.com/gocardless/stolon-pgbouncer/stolon-pgbouncer /usr/local/bin/stolon-pgbouncer
USER postgres
ENTRYPOINT ["/usr/local/bin/stolon-pgbouncer"]
