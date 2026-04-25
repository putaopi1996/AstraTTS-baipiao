#!/bin/sh
set -eu

PORT="${PORT:-7860}"
export ASPNETCORE_URLS="http://0.0.0.0:${PORT}"

exec dotnet astra-server.dll "$@"
