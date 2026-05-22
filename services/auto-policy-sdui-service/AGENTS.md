# auto-policy-sdui-service

## Purpose

`auto-policy-sdui-service` is the NestJS backend BFF for auto post-payment and endorsement SDUI journeys. It generates SDUI JSON for the frontend, invokes `@acko-sdui/flow-manager`, and proxies supporting APIs for documents, PI scheduling/status, ServiceOS location, and downstream policy/config calls.

## Source Of Truth

- Owning repo: `/Users/jayesh.mali/repos/auto-policy-sdui-service`
- Primary runtime: Node.js / NestJS
- Package manager: npm
- Local port: `3001`
- Service-local README: `/Users/jayesh.mali/repos/auto-policy-sdui-service/README.md`
- Runbook: `services/auto-policy-sdui-service/RUNBOOK.md`

## Structure Notes

| Area | Path | Purpose |
|---|---|---|
| Nest entrypoint | `src/main.ts` | Boots `AppModule`, dotenv, and optional New Relic. |
| Module wiring | `src/module/app.module.ts` | Registers controllers and services. |
| SDUI API | `src/controller/sdui.controller.ts` | Handles `POST /sdui/api/v1/next-node`. |
| Document API | `src/controller/document.controller.ts` | Upload/fetch/update document groups. |
| Firefly PI API | `src/controller/firefly.controller.ts` | PI slots, schedule/reschedule, status/detail. |
| Service layer | `src/service/*` | Downstream orchestration and proxy logic. |
| Downstream URLs | `src/clients/url-constants.ts` | Environment-sensitive base URLs and endpoint paths. |
| Default SDUI cache | `src/configs/defaultCache/*` | Default/fallback SDUI flow and node configs. |

## Integration Notes

- `auto-post-payment-service` calls this service through `/auto-post-payment/bff-service/sdui/api/v1/next-node`.
- The local frontend rewrite points `/auto-post-payment/bff-service/:slug*` to `http://localhost:3001/:slug*`.
- `POST /sdui/api/v1/next-node` requires either `proposal_ekey` or `policy_ekey` in `journeyRequest.data`.
- Fresh/post-payment journeys and endorsement journeys use different flow-manager config groups.

## Session Learnings

- Dependencies were initially missing and required `npm install`.
- The service was verified running on port `3001` during the session.
- Smoke checks that passed while it was running:
  - `GET http://localhost:3001/heartbeat` returned `200 OK` with body `OK`.
  - `GET http://localhost:3001/` returned `200 OK` with body `Hello World!!!`.
- After the user interrupted the run, the service was no longer listening on `3001`; restart it before frontend verification.

## Edit Guidance

- Read the owning repo README and relevant controller/service pair before changing behavior.
- Keep changes scoped to the target controller, service, client URL, config, or defaultCache node involved in the request.
- For local frontend work, start this BFF first so Next rewrites have a live backend.
