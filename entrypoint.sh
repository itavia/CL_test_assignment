#!/bin/sh
set -e

mkdir -p /usr/local/bundle/gems/bin

rm -f tmp/pids/server.pid

exec "$@"