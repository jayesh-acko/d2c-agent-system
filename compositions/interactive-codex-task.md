# Interactive Codex Task

Use this composition when a team member gives Codex a direct chat prompt and expects
an interactive, stepwise engineering workflow instead of a fixed terminal pipeline.

This is the default shape for normal Codex usage. It keeps the benefits of a workflow
while preserving the ability to ask the user for clarification when the task is
ambiguous, risky, or missing required context.

## When To Use

- user asks for a code change, bug investigation, PR review, design, support runbook, or repo
  explanation directly in Codex chat
- task needs service context and repo-specific rules
- task may need clarification before implementation
- task should be handled step by step instead of as one broad prompt

Use Archon or a runnable tool instead when the user explicitly wants a non-interactive
command workflow with predefined steps, artifacts, and hard gates.

## Inputs

- user prompt
- target repo or service, if provided
- Jira ticket, branch, PR, logs, payload, or concrete file paths, if provided
- explicit constraints such as read-only, minimal changes, plan-first, no PR, or verify locally

## Protocol

### 1. Classify The Task

Classify the request before acting:

- code change
- bug investigation
- PR review
- documentation
- architecture or design
- support or runbook
- repo explanation

If the classification is unclear and it changes the workflow, ask the user before
continuing.

### 2. Load Context

Load context in the repository-defined order:

1. root `AGENTS.md`
2. `core/AGENTS.md`
3. `core/context-loading.md`
4. relevant service overview in this repo
5. relevant skill or composition
6. target service repo `AGENTS.md` and service-local docs
7. repo files, branch state, logs, payloads, or PR details needed for the task

For service code changes, always read the service's `AGENTS.md` before making edits.

### 3. Restate The Working Understanding

Before making meaningful changes, identify:

- target repo and service
- requested outcome
- constraints from the user
- likely files, modules, APIs, or workflows involved
- assumptions that are currently being made

For small, low-risk tasks this can be brief. For branch-sensitive, production-impacting, or
cross-service tasks, make the understanding explicit before editing.

### 4. Resolve Uncertainty

First try to resolve uncertainty from available source material:

- code
- tests
- config
- logs
- payloads
- docs
- git history, when relevant

Ask the user only when the uncertainty affects correctness, behavior, ownership, branch
choice, data migration, external API contract, production risk, or approval scope.

When asking, make the question narrow and actionable. Do not ask broad questions that the
repo can answer.

### 5. Plan Before Editing

Create a plan before implementation when:

- the user explicitly asks for plan-first
- the task touches production behavior or customer-visible behavior
- the task spans multiple services or modules
- branch, ticket, or release scope is unclear
- the likely change is more than a very small local edit

The plan should include:

- files or areas likely to change
- intended behavior change
- verification commands or checks
- known risks or assumptions
- whether user approval is required before implementation

If approval is required, stop after the plan and wait for the user to approve.

### 6. Implement Narrowly

When implementation is approved or clearly safe:

- follow existing repo patterns
- make the smallest change that satisfies the request
- avoid unrelated refactors
- preserve user changes already present in the worktree
- do not revert cleanup or unrelated edits
- keep generated or mechanical changes separate from hand-written logic when practical

### 7. Verify

Run focused verification where practical:

- compile, unit test, lint, typecheck, or targeted smoke check
- inspect generated output when the task is documentation, diagram, or artifact generation
- report blocked or skipped verification directly

Do not claim behavior is verified if no relevant check was run.

### 8. Respond With The Result

Final response should include:

- what changed or what was found
- files touched, when code or docs changed
- verification performed
- remaining assumptions, risks, or next action

Keep the response short unless the user asked for detailed reasoning.

## Clarification Rules

Ask the user before proceeding when:

- required branch or Jira context is missing and the task depends on it
- multiple valid implementations would produce different product behavior
- code and docs contradict each other
- data migration or backward compatibility is involved
- an external API contract is ambiguous
- the user asked for read-only review or plan-first approval
- the task would require destructive git or filesystem actions

Do not ask the user when:

- the answer is directly discoverable from the repo
- the assumption is low-risk and can be stated clearly
- the task is a small documentation or formatting change
- the next step is only inspection

## Output Contract

For planning:

```md
## Plan

- Understanding:
- Files or areas:
- Proposed changes:
- Verification:
- Questions or approval needed:
```

For completion:

```md
## Result

- Changed:
- Verified:
- Notes:
```

For blocked work:

```md
## Blocked

- Known:
- Missing:
- Decision needed:
```
