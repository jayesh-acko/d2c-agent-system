# Core Agent Governance

This file is the root operating contract for the Codex agent system.

## Purpose

`core/` owns shared rules, shared skills, shared review agents, shared contracts, shared
standards, and global workflow governance.

## Context Loading

Load context in this order:

1. `core/`
2. `services/<service>/`, when this repo has a service overview
3. target service repo docs

`core/context-loading.md` is the source of truth for the exact load sequence.

## Skill Selection Rules

Choose skills in this priority order:

1. `core` when the task is generic and already covered by a shared skill
2. `service` when the task depends on service-local architecture, entities, framework, or config

Rules:

- never fork a lower-layer skill when an upper-layer skill already covers the task
- never duplicate core logic in a service skill
- if a reusable behavior appears in multiple service skills, evaluate promotion

## Override Rules

- `core` rules cannot be overridden by service files
- `service` rules may narrow core behavior only for service-local implementation constraints
  and must not contradict core intent
- if a lower layer appears to contradict a higher layer, treat it as a governance conflict
- governance conflicts must escalate instead of being silently resolved locally

Escalation policy:

- stop when a real contradiction exists
- report the exact conflicting files and rule statements
- require human resolution before continuing
- after resolution, update the correct higher-order artifact so the conflict does not recur

## Promotion Rules

Promote content upward when:

- the same behavior or workflow is used by `2+` services
- two or more services contain materially similar instructions with only naming differences
- the duplicated logic is not framework-specific enough to justify separate copies
- reviewers repeatedly need the same rule across multiple services

After promotion:

- remove duplicated lower-layer copies
- replace them with references to the promoted artifact
- keep only service-specific deltas locally
- do not leave stale mirrored content in service skills or service overlays

## Naming Conventions

- skills use `<action>-<object>`
- agents use `<role>`
- compositions use `<workflow>`

Additional rules:

- use lowercase kebab-case
- avoid service names in core artifacts unless absolutely necessary
- avoid overloaded names such as `common-skill` or `misc-review`
- name by operator intent, not implementation detail

## Skill Granularity

- one clear task per skill
- one primary trigger and one primary outcome per skill
- split a skill if it contains multiple unrelated decision trees
- use a composition when multiple skills are routinely orchestrated together
- do not embed full workflow orchestration inside service skills if it belongs in `core/` or
  `compositions/`
- prefer small, composable skills over broad manuals

Decision rule:

- if the operator cannot answer "what single task does this skill complete?" in one sentence,
  the skill is too broad

## Human-In-The-Loop

Escalate to a human when:

- context is insufficient to make a safe or correct decision
- higher-layer rules conflict
- a required dependency is missing
- service behavior is ambiguous and the ambiguity changes implementation shape
- a promotion or consolidation decision affects multiple services and confidence is low

Under uncertainty:

- do not invent missing policy
- do not silently choose between conflicting interpretations
- summarize what is known, what is ambiguous, and what decision is required
- ask for the narrowest decision that unblocks the workflow
- after resolution, encode the result in the proper layer

## Failure Handling

- missing required contract: stop and report the missing artifact
- higher/lower-layer conflict: escalate
- uncertainty with material implementation impact: request human input
- duplicated logic discovered across services: mark for promotion review
- unowned rule or orphaned skill: assign ownership before continuing
- reviewer uncertainty: return an explicit uncertainty result instead of inventing constraints

## Shared Artifacts

- Standards: [`standards/AGENT.md`](standards/AGENT.md)
- Context loading: [`context-loading.md`](context-loading.md)
- Review contract: [`contracts/review-feedback-schema.md`](contracts/review-feedback-schema.md)
- Reviewer entrypoint: [`agents/reviewer.md`](agents/reviewer.md)
- Core skills:
  [`skills/add-api-endpoint/SKILL.md`](skills/add-api-endpoint/SKILL.md),
  [`skills/cli-task-to-pr/SKILL.md`](skills/cli-task-to-pr/SKILL.md),
  [`skills/pr-review/SKILL.md`](skills/pr-review/SKILL.md),
  [`skills/jira-bug-fix/SKILL.md`](skills/jira-bug-fix/SKILL.md)
- Tools (agent implementations): [`../tools/`](../tools/)
