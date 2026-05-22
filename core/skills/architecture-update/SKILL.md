---
name: architecture-update
description: Keep d2c-agent-system service architecture docs current after committed code changes. Use after Codex commits or completes changes in any repository when the diff may alter a flow, high-level architecture, service boundary, external dependency, API contract, async behavior, state transition, data model, or runtime/config dependency. Run in a separate agent when subagents are available so documentation sync does not block the primary implementation agent.
---

# Skill: architecture-update

## Purpose

Update the relevant `d2c-agent-system/services/<service>/` architecture documentation after a
committed or completed code change introduces durable architecture knowledge.

This skill is a post-change documentation sync. It does not replace code review, tests, or the
owning service repo as source of truth.

## Invocation Model

Prefer running this skill in a separate agent after the implementation agent has completed a
commit or equivalent finalized change set.

Primary agent handoff should include:

- target repo path
- commit hash or diff range, such as `HEAD~1..HEAD`
- changed files
- short implementation summary
- known verification results and blockers

If subagents are unavailable, run this skill inline after implementation validation. Keep the
update narrow and do not delay urgent user handoff for broad documentation rewrites.

## Decision Gate

Inspect the committed diff before editing documentation.

Update architecture docs when the change includes any of:

- new or changed user/business flow
- new or changed API contract, route, request/response shape, or public interface
- new or changed downstream service dependency
- new or changed queue, event, cron, worker, callback, or async behavior
- new or changed state transition, policy/workflow/rule engine behavior, or orchestration path
- new or changed data model, persistence entity, collection/table, migration, or index
- new or changed runtime dependency, required config, secret, token, or environment variable
- material change to ownership boundaries between services

Skip documentation updates for:

- formatting-only changes
- tests-only changes that do not document a new contract
- logging-only changes without an operational invariant
- internal refactors that preserve existing flow and dependencies
- dependency version bumps with no architecture or runtime behavior change
- temporary debugging edits that are not committed as durable behavior

When in doubt, add a short note only if future agents would make a better implementation decision
because of it.

## Service Resolution

Resolve the service from the changed repository path first.

Use this order:

1. Match the repo path against `d2c-agent-system/core/repo-index.md`, when present.
2. Use the owning repo directory name as the service name.
3. If a `services/<service>/` folder already exists with a different normalized name, reuse the
   existing folder.

Default write target:

```text
/Users/jayesh.mali/repos/d2c-agent-system/services/<service>/ARCHITECTURE.md
```

If `services/<service>/` does not exist, create it.

If `services/<service>/AGENTS.md` does not exist, create a lightweight overview with:

- service name
- owning repo path
- where to find source-of-truth docs
- reminder that detailed service docs belong in the owning repo

If `services/<service>/ARCHITECTURE.md` does not exist, create it using the architecture sections
from `core/templates/service-docs.md` as the shape.

## Context To Read

Before editing:

1. `d2c-agent-system/AGENTS.md`
2. `d2c-agent-system/core/context-loading.md`
3. `d2c-agent-system/core/templates/service-docs.md`
4. existing `d2c-agent-system/services/<service>/AGENTS.md`, when present
5. existing `d2c-agent-system/services/<service>/ARCHITECTURE.md`, when present
6. owning service repo `AGENTS.md`, `ARCHITECTURE.md`, `RUNBOOK.md`, `TASKS.md`, and `README.md`
   when present
7. committed diff and the surrounding implementation needed to explain the architecture correctly

Read owning service repo files for context only. Do not edit the owning service repo unless the
user explicitly asked for service-local documentation changes.

## Update Rules

- Document durable architecture facts, not a raw transcript or patch summary.
- Prefer concise sections, tables, and flow steps that future Codex sessions can use.
- Preserve existing document structure when possible.
- Update an existing section instead of adding duplicate sections.
- Cite paths using repo-relative paths where useful.
- Keep implementation details at the level needed to route future changes safely.
- Mention external dependency names, config keys, events, state names, and data stores when they
  changed.
- Record known blockers only when they affect future setup, verification, or architecture decisions.
- Do not include secrets, tokens, cookies, or raw private payloads.
- Do not create `AGENT.md`; use `AGENTS.md`.

## Sequence Diagrams

Create or update a UML-style sequence diagram when the committed change introduces or materially
changes:

- cross-service request flow
- API orchestration
- async/event/worker flow
- state-machine, workflow, rule-engine, or policy issuance path
- dependency handoff between services or persistence layers

Prefer Mermaid `sequenceDiagram` inside `ARCHITECTURE.md` because it is lightweight markdown and
MIT-licensed. Use PlantUML only when the service docs already use PlantUML or the target rendering
environment does not support Mermaid.

Keep diagrams implementation-grounded:

- include only participants that matter to the flow
- use actual service names, APIs, events, queues, or data stores when known
- show important side effects such as DB writes, status updates, events, locks, retries, or
  downstream calls
- avoid decorative detail and low-level helper calls
- update an existing diagram instead of adding a duplicate

Mermaid example shape:

```mermaid
sequenceDiagram
    participant Client
    participant ServiceA
    participant ServiceB
    participant Store

    Client->>ServiceA: POST /api/v1/action
    ServiceA->>ServiceB: Fetch or mutate dependency
    ServiceB-->>ServiceA: Dependency response
    ServiceA->>Store: Persist state change
    ServiceA-->>Client: Action response
```

## Suggested Handoff Prompt

Use this shape when spawning the separate architecture-update agent:

```text
Use d2c-agent-system/core/skills/architecture-update/SKILL.md.

Repo path: <repo>
Diff range: <base>..<head>
Changed files:
<files>

Implementation summary:
<summary>

Check whether this committed change updates a service flow, architecture, dependency, API,
async behavior, state transition, data model, or runtime config. If yes, update the relevant
d2c-agent-system/services/<service>/ architecture docs and include or update a Mermaid sequence
diagram for changed flows. If no architecture update is needed, return that decision with the
reason. Do not edit the owning service repo.
```

## Validation

Before handoff:

- run `git -C /Users/jayesh.mali/repos/d2c-agent-system diff -- <changed-docs>`
- confirm only intended `d2c-agent-system` service docs and minimal discovery files changed
- confirm links and paths are valid enough for future context loading
- summarize whether an architecture update was applied or skipped, and why
