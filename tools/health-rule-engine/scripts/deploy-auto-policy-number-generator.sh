#!/usr/bin/env bash
set -euo pipefail

HOST="${HOST:-http://localhost:5012}"
DMN_FILE="${DMN_FILE:-/Users/jayesh.mali/repos/sureos/acko-camunda-config/auto/dmn/uat/policy/auto_policy_number_generator.dmn}"

curl --location --request POST "${HOST}/v2/deploy-xml?name=auto_policy_number_generator" \
  --header 'Content-Type: application/xml' \
  --data-binary "@${DMN_FILE}"
