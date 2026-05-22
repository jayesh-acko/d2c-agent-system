# auto-policy-sdui-service Runbook

## Local Setup

- Required runtime: Node.js 18 or above.
- Confirmed local runtime path on this machine: `/Users/jayesh.mali/.nvm/versions/node/v18.20.8/bin`.
- Package manager: npm.
- Local port: `3001`.

## Install Dependencies

```bash
cd /Users/jayesh.mali/repos/auto-policy-sdui-service
PATH=/Users/jayesh.mali/.nvm/versions/node/v18.20.8/bin:$PATH npm install
```

Notes:

- The repo uses private ACKO npm registries through `.npmrc`.
- If sandboxed install fails with DNS/network errors, rerun with approved network access.
- `npm install` may report audit vulnerabilities; do not run `npm audit fix` unless explicitly requested.

## Run Locally

```bash
cd /Users/jayesh.mali/repos/auto-policy-sdui-service
PATH=/Users/jayesh.mali/.nvm/versions/node/v18.20.8/bin:$PATH npm run start
```

Expected:

- The service binds to port `3001`.
- `package.json` sets `PORT=3001 nest start`.

## Health Checks

```bash
curl --include http://localhost:3001/heartbeat
curl --include http://localhost:3001/
lsof -nP -iTCP:3001 -sTCP:LISTEN
```

Expected:

- `/heartbeat` returns `HTTP/1.1 200 OK` and body `OK`.
- `/` returns `HTTP/1.1 200 OK` and body `Hello World!!!`.
- `lsof` shows a Node process listening on `*:3001`.

## Common Failures

| Symptom | Likely cause | Check | Fix |
|---|---|---|---|
| `npm: command not found` | Shell is using Codex bundled Node without npm | `which node`, `npm -v` | Use the NVM Node path in this runbook. |
| DNS errors during `npm install` | Network is blocked in sandbox | npm error mentions `ENOTFOUND` | Rerun install with approved network access. |
| `listen EPERM 0.0.0.0:3001` | Sandbox prevents binding the port | Startup logs | Rerun the service with approval outside the sandbox. |
| Frontend cannot fetch config | BFF is not running on `3001` | `curl localhost:3001/heartbeat` | Start/restart this service first. |

## Verification Before Frontend Work

Start and verify this service before running `auto-post-payment-service` locally. The frontend's local Next rewrite expects the BFF at `http://localhost:3001`.
