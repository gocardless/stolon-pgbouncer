#!/bin/sh
# Installs PgBouncer and the Postgres 14 client on an Ubuntu image. Shared by
# every Dockerfile in this repository that needs them.
#
# PgBouncer and Postgres come from the PostgreSQL project's apt repository
# (PGDG). apt-key is gone, so the repository key is installed as a keyring and
# referenced with signed-by.
set -eux

export DEBIAN_FRONTEND=noninteractive

apt-get update -y
apt-get install -y curl ca-certificates

install -d /usr/share/postgresql-common/pgdg
curl -fsSL -o /usr/share/postgresql-common/pgdg/apt.postgresql.org.asc \
  https://www.postgresql.org/media/keys/ACCC4CF8.asc
echo "deb [signed-by=/usr/share/postgresql-common/pgdg/apt.postgresql.org.asc] https://apt.postgresql.org/pub/repos/apt resolute-pgdg main" \
  > /etc/apt/sources.list.d/pgdg.list

apt-get update -y
apt-get install -y software-properties-common pgbouncer postgresql-client-14

mkdir -pv /var/run/postgresql /var/log/postgresql
