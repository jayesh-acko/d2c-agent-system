# auto-post-payment-service Runbook

## Local Setup

- Required runtime: Node.js 18 or above.
- Confirmed local runtime path on this machine: `/Users/jayesh.mali/.nvm/versions/node/v18.20.8/bin`.
- Package manager: npm.
- Local frontend port: `3000`.
- Required local backend: `auto-policy-sdui-service` on port `3001`.

## Startup Order

1. Start `auto-policy-sdui-service`.
2. Verify `http://localhost:3001/heartbeat`.
3. Start this Next.js frontend.
4. Verify `http://localhost:3000/api/health` and a browser route.

## Install Dependencies

```bash
cd /Users/jayesh.mali/repos/auto-post-payment-service
PATH=/Users/jayesh.mali/.nvm/versions/node/v18.20.8/bin:$PATH npm install
```

Notes:

- The repo uses private ACKO npm registries through `.npmrc`.
- If sandboxed install fails with DNS/network errors, rerun with approved network access.
- The package has a `preinstall` script that updates package-lock metadata and runs `npm-force-resolutions`.
- `npm install` may report audit vulnerabilities; do not run `npm audit fix` unless explicitly requested.

## Run Locally

```bash
cd /Users/jayesh.mali/repos/auto-post-payment-service
PATH=/Users/jayesh.mali/.nvm/versions/node/v18.20.8/bin:$PATH npm run dev
```

Expected:

- Next.js starts on `http://localhost:3000`.
- Local rewrites in `next.config.mjs` proxy `/auto-post-payment/bff-service/:slug*` to `http://localhost:3001/:slug*`.

## Health And Smoke Checks

```bash
curl --include http://localhost:3001/heartbeat
curl --include http://localhost:3000/api/health
lsof -nP -iTCP:3000 -sTCP:LISTEN
```

Expected:

- BFF `/heartbeat` returns `HTTP/1.1 200 OK` and body `OK`.
- Frontend `/api/health` returns `HTTP/1.1 200 OK` and JSON body `{"name":"Success"}`.
- `lsof` shows a Node process listening on `3000`.

## Useful Browser Routes

Fresh vehicle/post-payment route pattern:

```text
http://localhost:3000/auto-post-payment/<slug>?proposal_ekey=<proposal_ekey>&current_node=<node>
```

Endorsement route pattern:

```text
http://localhost:3000/auto-post-payment/endorsement/<slug>?proposal_ekey=<proposal_ekey>&policy_ekey=<policy_ekey>&current_node=<node>&endorsement_type=<type>
```

Use real proposal/policy keys when validating full SDUI rendering. Without valid keys, basic server health can pass while page data fetches still fail.

## Common Failures

| Symptom | Likely cause | Check | Fix |
|---|---|---|---|
| `npm: command not found` | Shell is using Codex bundled Node without npm | `which node`, `npm -v` | Use the NVM Node path in this runbook. |
| DNS errors during `npm install` | Network is blocked in sandbox | npm error mentions `ENOTFOUND` | Rerun install with approved network access. |
| Frontend page cannot fetch config | Local BFF is down | `curl localhost:3001/heartbeat` | Start/restart `auto-policy-sdui-service`. |
| `/auto-post-payment/bff-service/*` fails locally | Next rewrite target is unavailable | Check `next.config.mjs` and BFF port | Start BFF on `3001`. |
| Page redirects to login | Missing user session outside local bypass | Browser behavior or `_app.tsx` redirect | Use a valid local/auth context or test only health endpoints. |

## Session Status

During the documented session:

- `auto-policy-sdui-service` was verified on `3001`, then stopped after user interruption.
- `auto-post-payment-service` dependencies installed successfully.
- The frontend dev server was not started before interruption.
