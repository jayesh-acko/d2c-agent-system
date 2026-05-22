# Policy Response Transformer Context

## Background

The original `/Users/jayesh.mali/repos/prompt` folder contained large policy response samples used while working on policy response transformation and auto data-collection enrichment.

Those samples are now stored as structured prompt artifacts:

- `samples/maverick-policy-response.json`
- `samples/sureos-policy-response.json`

## Related Service Context

For health data collection auto enrichments, read:

- `/Users/jayesh.mali/repos/d2c-agent-system/services/health-data-collection-service/AGENTS.md`
- `/Users/jayesh.mali/repos/sureos/health-data-collection-service/README.md`

## Usage

When starting a complex transformation task, give Codex the path to this directory and ask it to read `PROMPT.md` plus the relevant sample files. Keep new large payloads under `samples/` and add short notes here explaining where they came from and why they matter.
