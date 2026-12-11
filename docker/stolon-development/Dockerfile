# check=skip=SecretsUsedInArgOrEnv
# STBOUNCER_FAILOVER_TOKEN below is a fixed, public value for the local
# playground only (the acceptance tests use the same one), not a real secret.

# Temporarily use the GoCardless stolon fork to install the keeper. This enables
# us to verify the metrics we're adding to the binaries.
FROM golang:1.17.8 AS stolon-fork
RUN set -x \
      && git clone https://github.com/gocardless/stolon.git \
      && cd stolon \
      && git checkout 221d75ff1185ec7305b96306c5a09fef281eb132 \
      && make all

# GoCardless runs the upstream pgbouncer_exporter for PgBouncer metrics. We use
# the same version here so the dashboards in this repo match what we have
# deployed internally.
FROM golang:1.17.8 AS pgbouncer-exporter
RUN set -x \
      && git clone https://github.com/prometheus-community/pgbouncer_exporter.git \
      && cd pgbouncer_exporter \
      && git checkout v0.4.1 \
      && make build

FROM ubuntu:resolute-20261123 AS base
ENV DEBIAN_FRONTEND=noninteractive

# PgBouncer and the Postgres 14 client, installed by a script shared between
# our Dockerfiles. See docker/install-postgres-deps.sh.
COPY docker/install-postgres-deps.sh /tmp/install-postgres-deps.sh
RUN /tmp/install-postgres-deps.sh && rm /tmp/install-postgres-deps.sh

# In addition to our base install of pgbouncer and postgresql-client, configure
# all the dependencies we'll need across our docker-compose setup along with
# convenience env vars to make stolon tooling function correctly.
FROM base

RUN set -x \
      && apt-get update -y \
      && apt-get install --no-install-recommends -y curl etcd-client supervisor postgresql-14

COPY --from=stolon-fork \
  /go/stolon/bin/stolon-keeper  \
  /go/stolon/bin/stolon-proxy \
  /go/stolon/bin/stolon-sentinel \
  /go/stolon/bin/stolonctl \
  /usr/local/bin/

COPY --from=pgbouncer-exporter /go/pgbouncer_exporter/pgbouncer_exporter /usr/local/bin/pgbouncer_exporter

ENV ETCDCTL_API=3 \
    CLUSTER_NAME=main \
    STOLONCTL_CLUSTER_NAME=main \
    STORE_BACKEND=etcdv3 \
    STOLONCTL_STORE_BACKEND=etcdv3 \
    STORE_ENDPOINTS=etcd-store:2379 \
    STOLONCTL_STORE_ENDPOINTS=etcd-store:2379 \
    STBOUNCER_FAILOVER_TOKEN=failover-token

# Cluster data is placed here, and required to be Postgres writeable
RUN mkdir /data && chown -R postgres:postgres /data

# Cluster WAL data may be placed here, and required to be Postgres writeable
RUN mkdir /wal && chown -R postgres:postgres /wal

# 5432 => Postgres
# 6432 => PgBouncer
# 7432 => stolon-proxy
# 8080 => stolon-pgbouncer (pauser)
# 9127 => pgbouncer_exporter (metrics)
# 9459 => stolon-keeper (metrics)
# 9446 => stolon-pgbouncer (metrics)
EXPOSE 5432 6432 7432 8080 9127 9459 9446
ENTRYPOINT ["supervisord", "-n", "-c"]
