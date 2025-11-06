#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MYSQL_CONTAINER="eattendance-mysql"
MYSQL_ROOT_PASSWORD="${MYSQL_ROOT_PASSWORD:-0000}"
MYSQL_DATABASE="${MYSQL_DATABASE:-attendance_system}"

log() {
  printf '\n[%s] %s\n' "$(date +%H:%M:%S)" "$1"
}

require_cmd() {
  if ! command -v "$1" >/dev/null 2>&1; then
    echo "Error: required command '$1' not found in PATH." >&2
    return 1
  fi
}

missing=0
for cmd in docker java; do
  if ! require_cmd "$cmd"; then
    missing=1
  fi
done

if (( missing )); then
  echo 'Install the missing commands above and rerun this script.' >&2
  exit 1
fi

if ! docker info >/dev/null 2>&1; then
  echo 'Error: Unable to reach the Docker daemon. Start Docker Desktop or your Docker service and retry.' >&2
  exit 1
fi

if ! docker ps -a --format '{{.Names}}' | grep -q "^${MYSQL_CONTAINER}$"; then
  log "Creating MySQL container '${MYSQL_CONTAINER}'"
  docker run \
    --name "${MYSQL_CONTAINER}" \
    -e MYSQL_ROOT_PASSWORD="${MYSQL_ROOT_PASSWORD}" \
    -e MYSQL_DATABASE="${MYSQL_DATABASE}" \
    -p 3306:3306 \
    -d mysql:8.0 \
    --default-authentication-plugin=mysql_native_password >/dev/null
else
  log "MySQL container '${MYSQL_CONTAINER}' already exists"
  docker start "${MYSQL_CONTAINER}" >/dev/null || true
fi

log 'Waiting for MySQL to accept connections'
until docker exec "${MYSQL_CONTAINER}" sh -c "mysqladmin ping -h127.0.0.1 -p\"${MYSQL_ROOT_PASSWORD}\" --silent" >/dev/null 2>&1; do
  sleep 2
  docker inspect --format '{{.State.Status}}' "${MYSQL_CONTAINER}" | grep -q '^running$' || {
    echo "Error: MySQL container '${MYSQL_CONTAINER}' stopped unexpectedly." >&2
    exit 1
  }
  printf '.'
done
printf '\n'

log 'Building Spring Boot backend'
(
  cd "${ROOT_DIR}/eAttendance"
  ./mvnw -B clean verify
)

if command -v flutter >/dev/null 2>&1; then
  for app in eattendance_faculty eattendance_student; do
    log "Fetching Flutter dependencies in ${app}"
    (
      cd "${ROOT_DIR}/${app}"
      flutter pub get
    )
  done
else
  log 'Skipping Flutter setup because flutter command is not available'
fi

log 'Setup complete. Run the Spring Boot app with ./eAttendance/mvnw spring-boot:run and launch Flutter apps with flutter run.'
