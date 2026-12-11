# stolon-pgbouncer/docker

This directory contains the docker image used by the stolon-pgbouncer
development environment. It is tagged as YYYYMMDDXX where XX is an index of build
for that day.

You can find Makefile targets to build and push these images in the root of the
project.

## stolon-development

Our docker-compose setup relies on this image to boot the different machine
roles, such as the supervised pgbouncer and keepers. Running `docker compose
build` will generate this image.
