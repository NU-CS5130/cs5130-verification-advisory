#!/usr/bin/env bash
# Entry point for the Docker image: `reproduce` (default), `dashboard`, or any other command.
set -euo pipefail
case "${1:-reproduce}" in
    reproduce) exec bash scripts/reproduce.sh ;;
    dashboard)
        bash scripts/reproduce.sh
        exec python -m http.server 8000 --bind 0.0.0.0 -d dashboard ;;
    *) exec "$@" ;;
esac
