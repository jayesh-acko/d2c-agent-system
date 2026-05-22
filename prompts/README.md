# Prompt Workspace

Use this folder for long, reusable prompts and supporting artifacts that should be easy to find in future Codex sessions.

## Structure

```text
prompts/
  complex-tasks/
    <task-name>/
      PROMPT.md
      context.md
      samples/
```

## Conventions

- Keep the main user-facing task in `PROMPT.md`.
- Put background notes, decisions, and prior findings in `context.md`.
- Store large payloads, response samples, screenshots, or generated artifacts under `samples/`.
- Prefer descriptive file names over generic names such as `data.txt`.
- Avoid secrets, tokens, cookies, and live credentials in prompt artifacts.
- When a prompt targets a service, include the owning repo path and service overview path.

## Suggested Prompt Shape

```md
# <Task Name>

## Goal

<What should Codex accomplish?>

## Target Repo

- path:
- branch:
- service overview:

## Context

<Durable background and decisions.>

## Inputs

- <sample or payload path>

## Requirements

- <behavioral requirement>
- <implementation requirement>
- <verification requirement>

## Verification

```bash
<commands to run>
```

## Output Expected

<Patch, plan, summary, PR, diagram, etc.>
```
