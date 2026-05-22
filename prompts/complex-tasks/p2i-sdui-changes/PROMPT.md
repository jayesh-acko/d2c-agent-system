# P2I SDUI Changes

## Goal

Use the captured SDUI and policy/proposal payloads in this folder to understand and validate the post-payment P2I journey changes for auto policy migration work.

## Inputs

- `create_policy_auto_buy.txt` - create-policy auto-buy request sample.
- `create-policy-workflow-response.json` - workflow response sample.
- `get-policy-by-policy-number.txt` - policy lookup request/response sample.
- `next-node.txt` - SDUI next-node request sample.
- `next-node-submission.txt` - SDUI next-node submission sample.
- `policy-response.json` - policy response sample.
- `proposal-response.txt` - proposal response sample.

## Usage Notes

- Treat all cookies and tokens as placeholders. Do not restore live cookies or auth values into these artifacts.
- Re-check current service contracts before using these payloads for implementation.
- Keep any new samples redacted and scoped to the minimum fields needed for the task.
