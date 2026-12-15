#!/usr/bin/env bash
# Builds and runs Terraforming Mars locally with Docker, then opens the new-game page.
#
# Usage:
#   scripts/play-local.sh [start|stop|restart|logs|status|reset]
#
# Environment:
#   TM_PORT  Host port to serve on (default 8080).
#
# Games are kept in the Docker volume `tm-db`, so they survive `stop` and `restart`.
# `reset` deletes that volume and with it every saved game.
set -euo pipefail

cd "$(dirname "$0")/.."

export TM_PORT="${TM_PORT:-8080}"
URL="http://localhost:${TM_PORT}"

log() {
  printf '\033[1;32m==>\033[0m %s\n' "$*"
}

die() {
  printf '\033[1;31mError:\033[0m %s\n' "$*" >&2
  exit 1
}

compose() {
  if docker compose version >/dev/null 2>&1; then
    docker compose "$@"
  elif command -v docker-compose >/dev/null 2>&1; then
    docker-compose "$@"
  else
    die "Docker Compose was not found. Update Docker Desktop, or install docker-compose."
  fi
}

ensure_docker() {
  command -v docker >/dev/null 2>&1 || die "docker was not found. Install Docker Desktop: https://www.docker.com/products/docker-desktop/"

  if docker info >/dev/null 2>&1; then
    return
  fi

  if [[ "$(uname)" == "Darwin" ]]; then
    log "Starting Docker Desktop..."
    open -ga Docker || die "Could not start Docker Desktop. Start it manually and run this script again."
  else
    die "The Docker daemon is not running. Start it and run this script again."
  fi

  for _ in $(seq 1 90); do
    if docker info >/dev/null 2>&1; then
      return
    fi
    sleep 2
  done
  die "Docker did not become ready within 3 minutes."
}

wait_for_server() {
  log "Waiting for the server at ${URL} ..."
  for _ in $(seq 1 120); do
    if curl -fsS -o /dev/null "${URL}/"; then
      return
    fi
    sleep 1
  done
  compose logs --tail 50
  die "The server did not respond within 2 minutes. See the logs above."
}

open_browser() {
  if command -v open >/dev/null 2>&1; then
    open "${URL}/new-game"
  elif command -v xdg-open >/dev/null 2>&1; then
    xdg-open "${URL}/new-game" >/dev/null 2>&1 || true
  fi
}

start() {
  ensure_docker
  log "Building and starting the container (the first build takes several minutes)..."
  compose up -d --build
  wait_for_server
  log "Ready: ${URL}/new-game"
  open_browser
  echo "Stop it with: $0 stop"
}

case "${1:-start}" in
  start) start ;;
  stop) ensure_docker; compose down ;;
  restart) ensure_docker; compose down; start ;;
  logs) ensure_docker; compose logs -f ;;
  status) ensure_docker; compose ps ;;
  reset) ensure_docker; compose down -v ;;
  *) die "Unknown command: $1 (expected start, stop, restart, logs, status or reset)" ;;
esac
