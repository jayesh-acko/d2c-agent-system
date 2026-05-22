# d2c-agent-system

Agent governance and tooling layer for Acko's engineering platform. Defines how AI
coding agents (Claude Code, Codex, etc.) operate across all services — what rules apply,
which skills to use, how to review code, and how to ship fixes end-to-end.

## Table of Contents

- [What this repo is](#what-this-repo-is)
- [Quick start — Automated Jira bug fix](#quick-start--automated-jira-bug-fix)
- [Repository layout](#repository-layout)
- [How agents load context](#how-agents-load-context)
- [Entry points by task](#entry-points-by-task)
- [Core layer](#core-layer)
- [Service layer](#service-layer)
- [Compositions](#compositions)
- [Tooling](#tooling)
- [Governance rules](#governance-rules)

---

## What this repo is

A **layered governance system** for AI coding agents working across Acko's services.
Instead of each service or agent reinventing rules, everything flows through two
layers:

```
core/       Shared workflow rules, reusable skills, review agents, standards, contracts
services/   High-level service overviews and pointers to the owning service repos
```

Core sets the shared operating model. Service-local files narrow it with implementation
facts, but never contradict it. See [`core/AGENTS.md`](core/AGENTS.md) for the full
contract.

On top of that: **runnable tools** (`tools/`), **Archon workflows** (`.archon/`), and
**slash commands** (`.claude/commands/`) that execute the skills end-to-end.

---

## Quick start — Automated Jira bug fix

Take a Jira ticket → get a merge-ready PR. Fetches the issue, diagnoses root cause,
generates a minimal patch, compiles it, reviews with fresh context, opens a PR, and
posts the RCA back to Jira — all hands-free.

**From any AI coding agent** in this workspace:

```
/fix-bug D2CP-1234
```

**From a terminal** via Archon (YAML workflow engine):

```bash
.archon/scripts/run-workflow.sh jira-bug-fix D2CP-1234
```

**Pipeline** (9 steps, hard gate at every decision point):

```
fetch → create-worktree → analyze → retrieve → diagnose
  → generate → apply → compile → review → create-pr → comment-jira
```

**Hard stops:** low-confidence diagnosis, zero patches applied, failed compile,
reviewer-flagged blockers. No PR gets opened if any gate fails.

Every step writes JSON artifacts to `.archon/runs/<TICKET>/` for a full audit trail.

Full details: [`.archon/README.md`](.archon/README.md).

---

## Repository layout

| Path | Purpose |
|---|---|
| [`core/`](core/) | Global governance, reusable skills, review agents, standards, contracts, templates |
| [`services/`](services/) | High-level service overviews and links to source-of-truth service docs |
| [`compositions/`](compositions/) | Multi-skill orchestration patterns (feature delivery, PR lifecycle) |
| [`tools/`](tools/) | Runnable implementations — currently the Jira bug-fix pipeline |
| [`.archon/`](.archon/) | Archon workflow definitions + wrapper scripts + run artifacts |
| [`.claude/`](.claude/) | Claude Code config — slash commands, settings |
| [`docs/`](docs/) | Design specs and implementation plans |
| [`AGENTS.md`](AGENTS.md) | Root operating contract — start here |

---

## How agents load context

Load order is **mandatory** and enforced by [`core/context-loading.md`](core/context-loading.md):

```
1. core/AGENTS.md                       ← global rules, skill selection, escalation
2. core/standards/* core/contracts/*    ← if relevant to the task
3. core/agents/* core/skills/*          ← if relevant
4. services/<service>/AGENTS.md         ← service overview in this repo, when present
5. target service repo AGENTS.md        ← source-of-truth service rules
6. target service repo docs             ← ARCHITECTURE.md, RUNBOOK.md, TASKS.md, local skills
```

---

## Entry points by task

| Task | Start here |
|---|---|
| Any code change to a service | [`core/skills/cli-task-to-pr/SKILL.md`](core/skills/cli-task-to-pr/SKILL.md) |
| Post-change architecture sync | [`core/skills/architecture-update/SKILL.md`](core/skills/architecture-update/SKILL.md) |
| Review a PR | [`core/skills/pr-review/SKILL.md`](core/skills/pr-review/SKILL.md) |
| Fix a Jira bug (interactive) | `/fix-bug <KEY>` slash command |
| Fix a Jira bug (terminal) | `.archon/scripts/run-workflow.sh jira-bug-fix <KEY>` |
| Add an API endpoint | [`core/skills/add-api-endpoint/SKILL.md`](core/skills/add-api-endpoint/SKILL.md) |
| Understand a service | `services/<service>/AGENTS.md` → target service repo docs |

---

## Core layer

Shared across everything. Lives in [`core/`](core/).

### Skills ([`core/skills/`](core/skills/))

| Skill | Purpose |
|---|---|
| [`add-api-endpoint`](core/skills/add-api-endpoint/) | Add any REST/GraphQL endpoint — framework-agnostic (Spring Boot, Django, Magento, …) |
| [`architecture-update`](core/skills/architecture-update/) | Post-change architecture documentation sync for flow, dependency, API, async, state, data-model, and runtime-config changes |
| [`cli-task-to-pr`](core/skills/cli-task-to-pr/) | Drive any code change from intake to merge-ready PR. Default entry for implementation work. |
| [`jira-bug-fix`](core/skills/jira-bug-fix/) | Automated pipeline: Jira issue → diagnose → patch → compile → review → PR |
| [`pr-review`](core/skills/pr-review/) | Structured PR review. Has two modes: interactive GitHub review, and `pre-pr-gate` for automated workflows. |

### Agents ([`core/agents/`](core/agents/))

| Agent | Role |
|---|---|
| [`reviewer.md`](core/agents/reviewer.md) | Root reviewer — orchestrates specialized review delegates |
| [`review-agent-flow.md`](core/agents/review-agent-flow.md) | Control-flow, side effects, null safety |
| [`review-agent-data-state.md`](core/agents/review-agent-data-state.md) | Contracts, schema, state transitions |
| [`review-agent-async.md`](core/agents/review-agent-async.md) | Queues, retries, idempotency, state machines |
| [`jira-bug-fixer.md`](core/agents/jira-bug-fixer.md) | Behavior spec for the Jira bug-fix agent |

### Standards ([`core/standards/`](core/standards/))

- [`documentation.md`](core/standards/documentation.md) — doc ownership, promotion, dedup rules
- [`design.md`](core/standards/design.md) — shared design guidance
- [`security.md`](core/standards/security.md) — workspace-wide security expectations
- [`invariants.md`](core/standards/invariants.md) — non-negotiable invariants:
  - `SOFT_DELETE_ONLY` — soft-deletable entities filter as active
  - `COMMS_NON_BLOCKING` — communication side effects never block core logic
  - `IDEMPOTENT_ASYNC` — async must be safe under retry/replay
  - `STATE_TRANSITIONS_VIA_SERVICE` — state changes go through service layer only

### Contracts ([`core/contracts/`](core/contracts/))

- [`review-feedback-schema.md`](core/contracts/review-feedback-schema.md) — standardized review output schema (status, findings, severity, confidence)

---

## Service layer

Lives in [`services/`](services/). This repo keeps only a high-level service overview and
pointers to the source-of-truth docs in the owning service repo.

Detailed service-specific files should live in the service repo itself, typically:

```
AGENTS.md
ARCHITECTURE.md
RUNBOOK.md
TASKS.md
skills/<service-specific-skill>/SKILL.md
```

This repo should not mirror those files. It should explain where the service lives, what it
does, and which local docs Codex should load next.

Use [`core/templates/service-docs.md`](core/templates/service-docs.md) when adding or
refreshing service-local documentation.

| Service | Overview |
|---|---|
| [`maverick`](services/maverick/) | Motor insurance policy storage and post-issuance operations |

Full mapping and repo inventory: [`core/repo-index.md`](core/repo-index.md).

---

## Compositions

Multi-skill orchestration workflows in [`compositions/`](compositions/).

| Composition | What it does |
|---|---|
| [`interactive-codex-task.md`](compositions/interactive-codex-task.md) | Common interactive state workflow for direct Codex prompts |
| [`feature-delivery.md`](compositions/feature-delivery.md) | Takes a user task + service context, invokes `cli-task-to-pr` + service-local skills when needed, produces a PR-ready result |
| [`pr-lifecycle.md`](compositions/pr-lifecycle.md) | Takes a PR diff, invokes `pr-review` + specialized review agents, produces structured findings |

---

## Tooling

Runnable implementations of core skills.

### [`tools/health-rule-engine/`](tools/health-rule-engine/) — Local health rule-engine setup

Runbook for starting `/Users/jayesh.mali/repos/sureos/health-sureos-rule-engine-service`
locally with Java 21, the `local` Spring profile, and Camunda 7 DMN deploy/evaluate checks.
Use it when validating SureOS rule-engine DMNs through local endpoints such as
`/v2/deploy-xml`, `/{ruleId}/evaluate`, and Camunda REST under `/engine-rest`.

### [`.archon/`](.archon/) — Workflow orchestration

- [`workflows/jira-bug-fix.yaml`](.archon/workflows/jira-bug-fix.yaml) — DAG definition
- [`scripts/`](.archon/scripts/) — wrapper scripts (create worktree, run each LLM step, comment Jira, write manifest, clean-output wrapper)
- [`README.md`](.archon/README.md) — pipeline overview, env vars, artifact locations
- [`REFERENCE.md`](.archon/REFERENCE.md) — Archon API reference
- `runs/<TICKET>/` — per-run artifacts (gitignored)

### [`.claude/commands/`](.claude/commands/) — Slash commands

- [`fix-bug.md`](.claude/commands/fix-bug.md) — `/fix-bug <TICKET>` — end-to-end pipeline as a native orchestration prompt

---

## Governance rules

From [`core/AGENTS.md`](core/AGENTS.md) — the non-negotiables:

- **Context load order is mandatory.** Core → service overview → target service repo. Never skip.
- **Skill priority.** Core > service-local. Never duplicate.
- **No override of higher layers.** Lower layers can only narrow within governance rules.
- **Stop on contradiction.** Don't resolve layer conflicts locally — escalate.
- **Promotion rule.** When 2+ services duplicate behavior, promote upward and remove the copies.
- **Human-in-the-loop triggers.** Escalate when context is insufficient, rules conflict,
  dependencies are missing, service behavior is ambiguous, or confidence is low on
  cross-service changes.
- **No invented policy.** If a rule is missing, ask for the narrowest unblocking decision.

---

## Design docs and plans

- [`docs/superpowers/specs/`](docs/superpowers/specs/) — design specs
- [`docs/superpowers/plans/`](docs/superpowers/plans/) — implementation plans

Recent: [Archon jira-bug-fix design](docs/superpowers/specs/2026-04-14-archon-jira-bug-fix-design.md) + [plan](docs/superpowers/plans/2026-04-14-archon-jira-bug-fix.md).
