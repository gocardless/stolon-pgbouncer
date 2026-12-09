PROG=bin/stolon-pgbouncer bin/stolon-pgbouncer-acceptance
PROJECT=github.com/gocardless/stolon-pgbouncer
VERSION=$(shell git rev-parse --short HEAD)-dev
BUILD_COMMAND=go build -ldflags "-X main.Version=$(VERSION)"

BASE_TAG=2026120701
STOLON_DEVELOPMENT_TAG=2026120701

# Port for the throwaway Postgres started by local-test. This avoids clashing with any
# Postgres you already have running on 5432.
LOCAL_PGPORT ?= 5433

# Images are published to GitHub Container Registry
BASE_IMAGE=ghcr.io/gocardless/stolon-pgbouncer-base
STOLON_DEVELOPMENT_IMAGE=ghcr.io/gocardless/stolon-development

.PHONY: all darwin linux test local-test clean test-acceptance docker-compose

all: darwin linux
darwin: $(PROG)
linux: $(PROG:=.linux_amd64)

bin/%.linux_amd64:
	CGO_ENABLED=0 GOOS=linux GOARCH=amd64 $(BUILD_COMMAND) -a -o $@ cmd/$*/main.go

bin/%:
	$(BUILD_COMMAND) -o $@ cmd/$*/main.go

generate:
	go generate ./...

test:
	go test -race -count=1 ./...

# Runs `make test` against a throwaway Postgres in a temporary directory. This needs
# postgres (initdb, pg_ctl), pgbouncer and etcd on your PATH. The Postgres is always
# stopped and removed afterwards, even if the tests fail.
local-test:
	@set -eu; \
	dir=$$(mktemp -d); \
	trap 'pg_ctl -D "$$dir/data" -m fast stop >/dev/null 2>&1 || true; rm -rf "$$dir"' EXIT; \
	trap 'exit 130' INT TERM HUP; \
	echo "Starting Postgres on port $(LOCAL_PGPORT) in $$dir"; \
	initdb -D "$$dir/data" -U postgres --auth=trust >/dev/null; \
	pg_ctl -D "$$dir/data" -l "$$dir/postgres.log" -w start \
	  -o "-p $(LOCAL_PGPORT) -k $$dir -c listen_addresses=127.0.0.1" >/dev/null; \
	PGHOST=127.0.0.1 PGPORT=$(LOCAL_PGPORT) PGUSER=postgres $(MAKE) test

test-acceptance: docker-compose
	go run cmd/stolon-pgbouncer-acceptance/main.go

clean:
	rm -rvf $(PROG) $(PROG:%=%.linux_amd64)

docker-compose: clean bin/stolon-pgbouncer.linux_amd64
	docker compose up --no-start
	docker compose start

docker-stolon-development: docker/stolon-development/Dockerfile
	docker build -f docker/stolon-development/Dockerfile -t $(STOLON_DEVELOPMENT_IMAGE):$(STOLON_DEVELOPMENT_TAG) .

publish-stolon-development: docker-stolon-development
	docker push $(STOLON_DEVELOPMENT_IMAGE):$(STOLON_DEVELOPMENT_TAG)
