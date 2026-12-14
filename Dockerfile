################################################################################
# build
################################################################################

FROM golang:1.27.5 AS build
COPY . /go/src/github.com/gocardless/stolon-pgbouncer
WORKDIR /go/src/github.com/gocardless/stolon-pgbouncer

RUN make bin/stolon-pgbouncer && mv -v bin/stolon-pgbouncer stolon-pgbouncer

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
