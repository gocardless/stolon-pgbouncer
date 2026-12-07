FROM ubuntu:resolute-20261123
ENV DEBIAN_FRONTEND=noninteractive

# PgBouncer and Postgres 14 come from the PostgreSQL project's apt repository
# (PGDG). apt-key is gone, so the repository key is installed as a keyring and
# referenced with signed-by.
RUN set -x \
      && apt-get update -y \
      && apt-get install -y curl ca-certificates \
      && install -d /usr/share/postgresql-common/pgdg \
      && curl -fsSL -o /usr/share/postgresql-common/pgdg/apt.postgresql.org.asc https://www.postgresql.org/media/keys/ACCC4CF8.asc \
      && echo "deb [signed-by=/usr/share/postgresql-common/pgdg/apt.postgresql.org.asc] https://apt.postgresql.org/pub/repos/apt resolute-pgdg main" > /etc/apt/sources.list.d/pgdg.list \
      && apt-get update -y \
      && apt-get install -y software-properties-common pgbouncer postgresql-client-14 \
      && mkdir -pv /var/run/postgresql /var/log/postgresql
