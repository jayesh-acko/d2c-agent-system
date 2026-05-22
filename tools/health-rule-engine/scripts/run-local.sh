#!/usr/bin/env bash
set -euo pipefail

SERVICE_REPO="${SERVICE_REPO:-/Users/jayesh.mali/repos/sureos/health-sureos-rule-engine-service}"
IMAGE_NAME="${IMAGE_NAME:-health-rule-engine:local}"
CONTAINER_NAME="${CONTAINER_NAME:-health-rule-engine}"
HOST_PORT="${HOST_PORT:-5012}"
SPRING_PROFILE="${SPRING_PROFILE:-local}"
SECRETS_FILE="${SECRETS_FILE:-${SERVICE_REPO}/local_secrets.json}"

if [[ ! -f "${SECRETS_FILE}" ]]; then
  echo "Missing secrets file: ${SECRETS_FILE}" >&2
  exit 1
fi

podman run --rm \
  --name "${CONTAINER_NAME}" \
  --publish "${HOST_PORT}:5012" \
  --env "SPRING_PROFILES_ACTIVE=${SPRING_PROFILE}" \
  --volume "${SECRETS_FILE}:/usr/app/local_secrets.json:ro" \
  "${IMAGE_NAME}"
