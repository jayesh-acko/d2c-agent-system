# Health Rule Engine Local Setup

Use this runbook to start `sureos/health-sureos-rule-engine-service` locally for Camunda 7 DMN deploy and evaluate workflows.

## Service

- Repo: `/Users/jayesh.mali/repos/sureos/health-sureos-rule-engine-service`
- Runtime: Spring Boot `3.2.2` with Camunda Platform `7.21.0-alpha3`
- Default local port: `5012`
- Local profile: `local`
- Local secrets file: `local_secrets.json`

## Preconditions

- ACKO VPN or internal network access is required for the local profile.
- Use Java 21 on the current branch. The machine default may be Java 14, so set `JAVA_HOME` explicitly.
- Maven must be able to write to `~/.m2` and resolve private ACKO dependencies.
- Port `5012` should be free, or pass a server port override.

Check Java and port:

```bash
cd /Users/jayesh.mali/repos/sureos/health-sureos-rule-engine-service

JAVA_HOME=/Users/jayesh.mali/Library/Java/JavaVirtualMachines/ms-21.0.11/Contents/Home \
mvn -version

lsof -nP -iTCP:5012 -sTCP:LISTEN
```

## Podman Setup

Use this path when Docker access is unavailable.

Podman CLI and Podman Desktop are expected locally:

```bash
podman --version
open -a "Podman Desktop"
```

The Podman machine must be running before building or running the image:

```bash
podman machine list
podman machine start podman-machine-default
podman info
```

If `podman machine start` reports that the macOS helper service is missing, install it from an interactive terminal because it needs sudo:

```bash
sudo /opt/homebrew/Cellar/podman/5.8.2/bin/podman-mac-helper install
podman machine stop podman-machine-default
podman machine start podman-machine-default
```

### Build Image

The local Containerfile lives in this tooling repo, but the build context is the service repo.

```bash
cd /Users/jayesh.mali/repos/d2c-agent-system/tools/health-rule-engine

./scripts/build-image.sh
```

Defaults:

- Service repo: `/Users/jayesh.mali/repos/sureos/health-sureos-rule-engine-service`
- Image: `health-rule-engine:local`

Override when needed:

```bash
SERVICE_REPO=/path/to/health-sureos-rule-engine-service \
IMAGE_NAME=health-rule-engine:test \
./scripts/build-image.sh
```

### Run Container

```bash
cd /Users/jayesh.mali/repos/d2c-agent-system/tools/health-rule-engine

./scripts/run-local.sh
```

Defaults:

- Host port: `5012`
- Container port: `5012`
- Spring profile: `local`
- Mounted secrets: `/Users/jayesh.mali/repos/sureos/health-sureos-rule-engine-service/local_secrets.json`

Override when needed:

```bash
HOST_PORT=5013 \
SPRING_PROFILE=local \
SECRETS_FILE=/absolute/path/to/local_secrets.json \
./scripts/run-local.sh
```

## Compile

```bash
cd /Users/jayesh.mali/repos/sureos/health-sureos-rule-engine-service

JAVA_HOME=/Users/jayesh.mali/Library/Java/JavaVirtualMachines/ms-21.0.11/Contents/Home \
mvn -DskipTests compile
```

Expected result: `BUILD SUCCESS`.

## Start

```bash
cd /Users/jayesh.mali/repos/sureos/health-sureos-rule-engine-service

JAVA_HOME=/Users/jayesh.mali/Library/Java/JavaVirtualMachines/ms-21.0.11/Contents/Home \
mvn spring-boot:run -Dspring-boot.run.profiles=local
```

If port `5012` is occupied:

```bash
JAVA_HOME=/Users/jayesh.mali/Library/Java/JavaVirtualMachines/ms-21.0.11/Contents/Home \
mvn spring-boot:run \
  -Dspring-boot.run.profiles=local \
  -Dspring-boot.run.arguments="--server.port=5013"
```

Expected startup signals:

- `Tomcat started on port 5012`
- `Process Engine default created`
- Postgres connection to `health_sureos_rule_engine_dev`
- Mongo connection to `declarations-uat`

## Verify

```bash
curl --silent --show-error http://localhost:5012/actuator/health
```

Expected:

```json
{"status":"UP"}
```

```bash
curl --silent --show-error http://localhost:5012/engine-rest/engine
```

Expected:

```json
[{"name":"default"}]
```

## Deploy DMN XML

```bash
curl --location --request POST 'http://localhost:5012/v2/deploy-xml?name=<dmn_file_name_without_extension>' \
  --header 'Content-Type: application/xml' \
  --data-binary '@/absolute/path/to/your-rule.dmn'
```

The endpoint returns the deployed DMN XML. The decision key is the DMN `decision id`, not necessarily the file name.

Confirm deployment:

```bash
curl --silent --show-error \
  'http://localhost:5012/engine-rest/decision-definition/key/<ruleId>?latestVersion=true'
```

For the auto policy-number generator DMN:

```bash
cd /Users/jayesh.mali/repos/d2c-agent-system/tools/health-rule-engine

./scripts/deploy-auto-policy-number-generator.sh
```

## Evaluate Rule

Use the service wrapper:

```bash
curl --location --request POST 'http://localhost:5012/<ruleId>/evaluate' \
  --header 'Content-Type: application/json' \
  --data '{
    "flag": true
  }'
```

Successful responses use this shape:

```json
{
  "success": true,
  "response": {
    "version": 1,
    "result": [
      {
        "result": "LOCAL_OK"
      }
    ]
  },
  "error": null
}
```

You can also use Camunda REST directly when needed:

```bash
curl --location --request POST \
  'http://localhost:5012/engine-rest/decision-definition/key/<ruleId>/evaluate' \
  --header 'Content-Type: application/json' \
  --data '{
    "variables": {
      "flag": {
        "value": true,
        "type": "Boolean"
      }
    }
  }'
```

## Stop

Find and stop the process:

```bash
lsof -nP -iTCP:5012 -sTCP:LISTEN
kill <PID>
```

## Common Failures

- `release version 21 not supported` or wrong Java version: set `JAVA_HOME` to Java 21 before running Maven.
- `Operation not permitted` while writing `~/.m2` or binding localhost: rerun outside sandbox/local permission restrictions.
- Private dependency resolution failure for ACKO artifacts: verify Maven Nexus access and local Maven settings.
- Startup fails around DB/Mongo: verify VPN/internal network access and `local_secrets.json`.
- `No matching decision definition with key`: the DMN was not deployed, lookup raced deployment completion, or the `ruleId` does not match the DMN `decision id`.
- `podman info` cannot connect after machine startup: install the Podman macOS helper from an interactive terminal, then restart the Podman machine.
