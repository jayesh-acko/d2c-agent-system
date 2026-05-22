---
name: pr-review
description: Structured pull request review that finds production risks and removes false positives. Use this skill whenever the user asks to review, check, audit, or scan a PR, diff, branch, or set of changes — including GitHub PR URLs, branch names, or "review my changes." Also use when the user has finished implementation and wants a quality check before merging.
version: v2
---

# Skill: pr-review

## Purpose

Run a structured pull-request review that finds real production risks, removes false positives,
and returns actionable findings the user can selectively post as inline review comments.

## Modes

This skill supports two invocation modes. Default is **interactive-github-pr**; Archon
invokes with **pre-pr-gate**.

### interactive-github-pr (default — no flag needed)

The behavior documented in all Steps below, including Step 10 (post inline comments
after human approval). Input: a GitHub PR URL or `<owner>/<repo>` + `<number>`.

### pre-pr-gate (Archon-driven, auto-gating)

Invoked via Archon AI node with `mode: pre-pr-gate`. All Steps run EXCEPT Step 10
(posting to GitHub is skipped). Adaptations:

- **Input:** local `git diff origin/$BASE...HEAD` from within a git worktree at
  `$worktree`. The ticket, diagnosis, and proposal live in `$run_dir/`.
- **Blast-radius context (Step 3):** taken from `$run_dir/diagnosis.json`
  (`root_cause`, `edit_targets`) and `$run_dir/issue.json`, not from a PR description.
- **Specialized agents (Step 6):** dispatched IF Archon supports sub-agent fan-out
  from an AI node. Else fall back to global checks only (Step 7). Either behavior is
  acceptable in Phase 1. Decided at YAML-write time, not at skill invocation.
- **Output — schema-contracted `$run_dir/review.json`:**
  ```json
  {
    "blockers": [{"file": "...", "line": 12, "issue": "..."}],
    "majors":   [{"file": "...", "line": 34, "issue": "..."}],
    "minors":   [{"file": "...", "line": 56, "issue": "..."}],
    "verdict":  "APPROVE | BLOCK"
  }
  ```
  `verdict` is `BLOCK` iff `blockers` is non-empty.
- **Severity mapping from interactive mode → pre-pr-gate:**
  - Critical → BLOCKER (will cause production failure; reachable failure path proven)
  - Important → MAJOR (likely to cause bugs under realistic conditions)
  - Minor → MINOR (code quality / edge case)
- **Step 10 (posting) is SKIPPED.** Write `review.json` and exit.
- **Gate behavior:** Archon reads `review.json` and opens a PR only when `verdict ==
  "APPROVE"`. No retries, no feedback loops.
- **Fresh-context invariant:** the Archon subagent running this mode has no prior
  patch-generation history in its context. Respect this — the value of the gate is
  that the reviewer did not write the code. Do not probe for or include
  diagnose/generate artifacts beyond the two JSON files named above.

Do NOT invent findings to fill severity tiers. An empty `blockers` array with a thorough
review is a correct and expected outcome. Step 8's de-noising still applies: every
finding must have a reachable failure path and observable impact.

## When To Use

Use when a user asks to review, analyze, or scan a pull request, diff, or pending change for
bugs, regressions, contract breaks, and business-critical risk.

## Dependencies

### Required

- [`../../agents/reviewer.md`](../../agents/reviewer.md)
- [`../../contracts/review-feedback-schema.md`](../../contracts/review-feedback-schema.md)

### Contextual

- [`../../../compositions/pr-lifecycle.md`](../../../compositions/pr-lifecycle.md)
- service `ARCHITECTURE.md`
- service `docs/design-docs/core-beliefs.md`
- service `docs/exec-plans/tech-debt-tracker.md`
- service `docs/generated/*` references when contracts or schema are involved

## Steps

### 1. Fetch the PR

Gather all available context before reading code:

```bash
# metadata: title, body, author, files, commits, base/head branches
gh pr view <number> --repo <owner/repo> --json title,body,baseRefName,headRefName,additions,deletions,changedFiles,commits,files,state,author,url

# full diff
gh pr diff <number> --repo <owner/repo>

# existing reviews — avoid duplicating feedback already given
gh api repos/<owner/repo>/pulls/<number>/comments
```

If the user provides a GitHub PR URL, extract `owner/repo` and `number` from it.

### 2. Understand intent

Classify the change as bugfix, feature, refactor, or config. Use the PR title, description, commit
messages, and branch name to establish intent. Infer from the diff and changed code paths if the
PR description is weak or empty.

### 3. Blast-radius analysis

Identify:
- impacted entry points and hot paths
- async paths and background processing touched
- downstream dependencies and cross-service contracts
- what must not break

### 4. Load context before judging

Read the diff first, then full method bodies of changed code, then callers outward. Inspect
callees only when behavior is unclear. The diff alone is never enough — changes that look safe
in isolation often break invariants visible only in the surrounding code.

### 5. Choose review depth by area

- **Deep review**: hot paths, async processing, state transitions, payment flows, shared domain
  utilities, security-sensitive code
- **Standard review**: service logic, business rules, integration calls
- **Shallow review**: DTO-only or enum-only changes, config formatting, import reordering —
  unless they affect contracts or runtime behavior

### 6. Run area-specific scans

Load [`../../agents/reviewer.md`](../../agents/reviewer.md) and follow its dispatch rules.
The reviewer selects applicable specialized agents:
- [`../../agents/review-agent-flow.md`](../../agents/review-agent-flow.md) — control flow, side effects, null safety
- [`../../agents/review-agent-data-state.md`](../../agents/review-agent-data-state.md) — contracts, schema, state transitions
- [`../../agents/review-agent-async.md`](../../agents/review-agent-async.md) — queues, retries, idempotency

Each agent runs independently. Do not skip this step — the specialized agents catch classes of
risk that the global checks alone miss.

### 7. Run global checks

Apply these checks to every PR regardless of area:

- **Control flow**: new early returns, skipped side effects, unreachable logic
- **Null safety**: unsafe chained access, nullable repository results, unsafe `Optional.get()`
- **Entity / DB safety**: schema alignment, soft delete discipline, migration presence, FK/type drift
- **State transitions**: invalid jumps, inconsistent partial updates, retry safety
- **Concurrency / idempotency**: duplicate events, replay safety, race conditions, missing guards
- **Error handling**: swallowed exceptions, retry gaps, inconsistent failure states
- **Performance**: DB calls in loops, N+1 risk, blocking work in async paths
- **Observability**: traceable logs, missing context, sensitive data leakage, hot-path log noise
- **API / contract safety**: field removal, type change, rename, nullability shift, semantic drift
- **Security**: hardcoded credentials or secrets in config/code, missing auth on new endpoints,
  injection vectors, sensitive data in logs or responses
- **Configuration correctness**: annotations that require companion annotations to function (e.g.,
  `@Async` requires `@EnableAsync`), missing Spring/framework wiring, bean lifecycle issues
- **Tests / validation**: critical-path change with no reliable validation path

### 8. De-noise findings

This is where review quality is made or broken. For each finding, ask:

1. **Is there a reachable failure path?** Can you trace a realistic input or execution sequence
   that hits this bug? If you can't construct one, drop the finding.
2. **Is the impact observable?** Does it cause a crash, incorrect data, missed side effect, broken
   contract, or security exposure? "Could theoretically be a problem" is not observable impact.
3. **Is it already handled?** Check surrounding code, caller context, and framework behavior.
   Something that looks wrong in the diff might be safe in context.
4. **Is it a duplicate?** Multiple symptoms of the same root cause should be one finding, not many.
5. **Is it actionable?** The author needs to know what to do. A finding without a clear fix or
   investigation path is noise.

Remove: speculative findings, style nitpicks that don't affect correctness, issues in unchanged
code that aren't relevant to the call chain, stale debt not introduced by this PR.

### 9. Categorize and present findings

Group findings into severity tiers and present as a structured summary:

- **Critical**: Will cause production failures, data corruption, or security vulnerabilities.
  Must fix before merge.
- **Important**: Likely to cause bugs or significant issues under realistic conditions.
  Should fix before merge.
- **Minor**: Code quality, edge cases, or improvements that won't block merge.

Present each finding with:
- A short title
- The file and what's wrong
- Why it matters (the reachable failure path and observable impact)
- Suggested fix when possible

Format as a numbered list or table so the user can reference findings by number when deciding
which to post.

### 10. Post after human approval

Wait for the user to tell you which findings to post and how. Common user responses:
- "Post 2, 3, and 5 as comments" — post the selected findings
- "Add 1 as tech debt" — frame the comment as a tech debt note, not a blocker
- "Post all" — post everything
- "Skip it" — don't post

**Posting method**: Use the GitHub review API to post inline comments on specific file lines.
This is far more useful than a single `gh pr comment` because authors see feedback in context.

```bash
gh api repos/<owner/repo>/pulls/<number>/reviews --method POST --input - << 'EOF'
{
  "commit_id": "<head_commit_sha>",
  "event": "COMMENT",
  "comments": [
    {
      "path": "src/path/to/File.java",
      "line": 42,
      "side": "RIGHT",
      "body": "Finding text here"
    }
  ]
}
EOF
```

Map each finding to the most relevant changed line in the diff. If a finding spans multiple
files, attach it to the primary file where the fix should happen.

Do not post without explicit approval. Do not summarize instead of posting findings.

## Review Discipline

- Use the freshest available PR state when rechecking a change
- Read full changed methods and trace callers before concluding behavior
- Treat business invariants and service contracts as higher-signal than style issues
- Do not block on poor PR descriptions if the diff makes intent recoverable
- Check existing PR comments and reviews before posting — do not duplicate feedback already given

## Validation

- each Critical or High finding is reproducible or strongly evidenced by the loaded context
- each retained finding has both a reachable failure path and an observable impact
- findings are de-duplicated and root-cause oriented
- output matches the shared review schema
- uncertainty is explicit where context is insufficient

### Success criteria

A good review:

- identifies real production risks
- avoids noise and duplication
- focuses on critical execution paths
- surfaces root causes instead of symptoms
- is actionable and precise
- presents findings so the user can efficiently decide what to post

## Do Not

- do not rely only on the diff — read surrounding code
- do not validate against stale branch state when fresher PR state is available
- do not re-raise resolved debt without checking current context
- do not review untouched files unless tracing the call chain
- do not emit speculative or low-confidence findings
- do not prioritize style issues over correctness or risk
- do not summarize the PR instead of producing findings
- do not post comments without explicit user approval
- do not use `gh pr comment` for individual findings — use the review API for inline comments
