PROG=bin/stolon-pgbouncer bin/stolon-pgbouncer-acceptance
PROJECT=github.com/gocardless/stolon-pgbouncer
VERSION=$(shell git rev-parse --short HEAD)-dev
BUILD_COMMAND=go build -ldflags "-X main.Version=$(VERSION)"

BASE_TAG=2026120701
STOLON_DEVELOPMENT_TAG=2026120701

# Images are published to GitHub Container Registry
BASE_IMAGE=ghcr.io/gocardless/stolon-pgbouncer-base
STOLON_DEVELOPMENT_IMAGE=ghcr.io/gocardless/stolon-development

.PHONY: all darwin linux test clean test-acceptance docker-compose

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

test-acceptance: docker-compose
	go run cmd/stolon-pgbouncer-acceptance/main.go

clean:
	rm -rvf $(PROG) $(PROG:%=%.linux_amd64)

docker-compose: clean bin/stolon-pgbouncer.linux_amd64
	docker-compose up --no-start
	docker-compose start

docker-base: docker/base/Dockerfile
	docker build -t $(BASE_IMAGE):$(BASE_TAG) docker/base

docker-stolon-development: docker/stolon-development/Dockerfile
	docker build -t $(STOLON_DEVELOPMENT_IMAGE):$(STOLON_DEVELOPMENT_TAG) docker/stolon-development

publish-base: docker-base
	docker push $(BASE_IMAGE):$(BASE_TAG)

publish-stolon-development: docker-stolon-development
	docker push $(STOLON_DEVELOPMENT_IMAGE):$(STOLON_DEVELOPMENT_TAG)
