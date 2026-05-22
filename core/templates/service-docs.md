# Service Documentation Template

Use this template when onboarding a service to Codex. The detailed files live in the
service repo itself. This repo may keep only a short service overview and a pointer to
the source-of-truth files.

## Required Files

Every service repo should define these files at the repo root:

```text
AGENTS.md
ARCHITECTURE.md
RUNBOOK.md
TASKS.md
```

Add service-local skills only when the workflow is repeated and genuinely specific to
that service:

```text
skills/<service-specific-skill>/SKILL.md
```

## File Ownership

| File | Purpose | Owner |
|---|---|---|
| `AGENTS.md` | Codex entrypoint, service rules, required context, edit boundaries | service team |
| `ARCHITECTURE.md` | service structure, data model, external dependencies, major flows | service team |
| `RUNBOOK.md` | local setup, debugging, operational checks, common failures | service team |
| `TASKS.md` | repeated service task patterns and links to skills/runbooks | service team |
| `skills/*/SKILL.md` | service-specific reusable workflows | service team |

## AGENTS.md

`AGENTS.md` is the first file Codex must read inside the service repo.

```md
# <service-name> Agent Guide

## Purpose

<One paragraph describing what the service owns.>

## Required Context

Before making changes, read:

1. `ARCHITECTURE.md`
2. `RUNBOOK.md`, when debugging, running locally, or verifying behavior
3. `TASKS.md`, when the request matches a repeated service task
4. relevant service-local `skills/*/SKILL.md`

## Source Of Truth

- repo path:
- default branch:
- Jira project:
- primary runtime:
- build/test command:
- local run command:

## Service Rules

- <rule that affects implementation or verification>
- <rule that prevents unsafe changes>
- <rule about branch, Jira, PR, or release expectations>

## Edit Boundaries

- safe to edit:
- ask before editing:
- do not edit without explicit approval:

## Verification

- compile:
- unit tests:
- integration tests:
- smoke checks:

## Escalation

Ask the user before proceeding when:

- <service-specific uncertainty that changes behavior>
- <service-specific production/customer risk>
- <service-specific ownership or approval gate>
```

## ARCHITECTURE.md

`ARCHITECTURE.md` explains how the service works. It should help Codex find the right
code path quickly without replacing the code as source of truth.

```md
# <service-name> Architecture

## Responsibility

<What the service owns and what it does not own.>

## Runtime

- language/framework:
- package/build tool:
- entrypoint:
- deployment unit:

## Module Map

| Area | Path | Purpose |
|---|---|---|
| API layer |  |  |
| service/business layer |  |  |
| persistence layer |  |  |
| clients/integrations |  |  |
| async/consumers/jobs |  |  |
| config |  |  |

## Main Flows

### <flow-name>

1. <entrypoint>
2. <important service calls>
3. <external calls or DB writes>
4. <result or side effect>

## Data Model

| Entity/Table/Collection | Purpose | Important fields |
|---|---|---|
|  |  |  |

## External Dependencies

| Dependency | Direction | Purpose | Config |
|---|---|---|---|
|  | inbound/outbound |  |  |

## Invariants

- <business or technical invariant>
- <state transition rule>
- <idempotency/retry rule>

## Common Change Areas

| Change type | Start here | Notes |
|---|---|---|
| add API |  |  |
| change business rule |  |  |
| add config |  |  |
| add migration |  |  |
| debug issue |  |  |
```

## RUNBOOK.md

`RUNBOOK.md` is for running, debugging, and verifying the service.

````md
# <service-name> Runbook

## Local Setup

- required runtime:
- required env vars:
- required secrets:
- dependency services:

## Run Locally

```bash
<command>
```

## Test And Build

```bash
<compile command>
<unit test command>
<focused test command example>
```

## Logs

- local logs:
- staging/prod log source:
- useful search fields:

## Health Checks

```bash
<health check command>
```

## Common Failures

| Symptom | Likely cause | Check | Fix |
|---|---|---|---|
|  |  |  |  |

## Operational Procedures

### <procedure-name>

1. <step>
2. <verification>
3. <rollback or follow-up>

## Verification APIs Or Queries

```bash
<curl or command>
```
````

## TASKS.md

`TASKS.md` maps common prompts to the right workflow. Keep this file short and link out
to skills or runbook sections for details.

````md
# <service-name> Task Guide

## Task Routing

| User asks for | Use | Start with |
|---|---|---|
| add or change API | core `add-api-endpoint` skill | `ARCHITECTURE.md` API layer |
| debug runtime issue | core development workflow + `RUNBOOK.md` | logs and payload |
| change business behavior | core development workflow | relevant module map row |
| review PR | core `pr-review` skill | PR diff and changed files |

## Service-Specific Tasks

### <task-name>

- when to use:
- required context:
- implementation path:
- verification:
- ask before:

## Repeated Prompts

Use these as examples only. Developers can still give direct prompts.

```text
<example direct prompt>
```
````

## Service-Local SKILL.md

Create a service-local skill only when `TASKS.md` is not enough because the workflow has
multiple repeated decisions, service-specific rules, or service-specific verification.

```md
# <skill-name>

## Trigger

Use when:

- <specific repeated task>

## Inputs

- <required input>

## Workflow

1. load service `AGENTS.md`
2. load required architecture/runbook/task sections
3. inspect the exact code paths
4. ask for missing decisions that affect behavior
5. implement narrowly
6. verify with service-specific checks

## Output

- changed files:
- verification:
- risks:
```

## Service Overview In d2c-agent-system

For each service, this repo may keep a lightweight overview at:

```text
services/<service>/AGENTS.md
```

Use this only as a pointer, not as a duplicate of service-local docs.

```md
# <service-name> Overview

## Purpose

<One paragraph service summary.>

## Source Of Truth

- repo: `/Users/jayesh.mali/repos/<service>`
- service docs: `/Users/jayesh.mali/repos/<service>/AGENTS.md`

## Load Next

1. target service repo `AGENTS.md`
2. target service repo `ARCHITECTURE.md`
3. target service repo `RUNBOOK.md` or `TASKS.md`, depending on the request

## Notes

- <short repo-specific pointer only>
```

## Rules

- Do not duplicate full architecture or runbook content in `d2c-agent-system`.
- Keep service-specific facts in the service repo.
- Promote repeated cross-service behavior into `core/`.
- Ask before creating service-local skills for one-off tasks.
