#!/usr/bin/env bash
set -euo pipefail

TOOL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SERVICE_REPO="${SERVICE_REPO:-/Users/jayesh.mali/repos/sureos/health-sureos-rule-engine-service}"
IMAGE_NAME="${IMAGE_NAME:-health-rule-engine:local}"

podman build \
  --file "${TOOL_DIR}/Containerfile" \
  --tag "${IMAGE_NAME}" \
  "${SERVICE_REPO}"
