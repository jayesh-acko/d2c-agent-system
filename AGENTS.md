# d2c-agent-system

This repository is the agent governance and tooling layer for Acko's engineering platform.
It defines how Codex agents operate across all services.

## On Every Thread

Load context in this order before doing anything:

1. [`core/AGENTS.md`](core/AGENTS.md) — global rules, skill selection, override policy, escalation
2. [`core/context-loading.md`](core/context-loading.md) — exact load sequence for any task
3. Relevant service overview — `services/<service>/AGENTS.md`, if this repo has one
4. Relevant skill — `core/skills/<skill>/SKILL.md`
5. Target service repo docs — the service's own `AGENTS.md`, architecture docs, runbooks, and
   service-local skills

This order is mandatory. Service-local files narrow core guidance. They do not contradict it.
If a contradiction appears, stop and escalate — do not resolve it locally.

## What Lives Here

| Layer | Path | Purpose |
|---|---|---|
| Governance | `core/` | Global rules, agents, skills, contracts, standards |
| Service overviews | `services/` | High-level service maps and pointers to the real service repos |
| Workflows | `compositions/` | Multi-skill orchestration patterns |
| Tools | `tools/` | Runnable agent implementations backed by core skills |

## Entry Points By Task Type

| Task | Start here |
|---|---|
| Any code change to a service | `core/skills/cli-task-to-pr/SKILL.md` |
| Post-change architecture sync | `core/skills/architecture-update/SKILL.md` |
| Review a PR | `core/skills/pr-review/SKILL.md` |
| Fix a Jira bug | `core/skills/jira-bug-fix/SKILL.md` + `core/agents/jira-bug-fixer.md` |
| Add an API endpoint | `core/skills/add-api-endpoint/SKILL.md` |
| Understand a service | `services/<service>/AGENTS.md` → target service repo docs |

## Tools

Runnable implementations are in `tools/`. Each tool is backed by a core skill.

| Tool | Skill | Entry point |
|---|---|---|
| `tools/health-rule-engine/` | Local runbook | `tools/health-rule-engine/README.md` |
