# auto-post-payment-service

## Purpose

`auto-post-payment-service` is the Next.js frontend BFF/app for auto post-payment and endorsement journeys. It fetches SDUI configs from `auto-policy-sdui-service`, renders them with `@acko-sdui/ui-parser`, maps SDUI widgets to React components, and maps SDUI actions to client-side handlers.

## Source Of Truth

- Owning repo: `/Users/jayesh.mali/repos/auto-post-payment-service`
- Primary runtime: Node.js / Next.js 12 / React
- Package manager: npm
- Local port: `3000`
- Backend dependency: `auto-policy-sdui-service` on `localhost:3001`
- Service-local README: `/Users/jayesh.mali/repos/auto-post-payment-service/README.md` exists but is currently empty.
- Runbook: `services/auto-post-payment-service/RUNBOOK.md`

## Structure Notes

| Area | Path | Purpose |
|---|---|---|
| App wrapper | `pages/_app.tsx` | Theme, Redux wrapper, analytics, login redirect, loader/error UI. |
| Fresh journey route | `pages/auto-post-payment/[slug]/index.tsx` | Fetches fresh-vehicle SDUI config and renders the page. |
| Prefixed route | `pages/[prefix-path]/auto-post-payment/[...slug]/index.tsx` | Variant route for prefixed paths. |
| Endorsement route | `pages/auto-post-payment/endorsement/[...slug]/index.tsx` | Fetches endorsement SDUI config and renders endorsement screens. |
| Client services | `service/client/*` | Browser-side API wrappers. |
| Server services | `service/server/*` | SSR-side API wrappers such as user details and config fetch. |
| Widget registry | `widgets/widgetsMap.tsx` | Maps SDUI widget types to React widgets. |
| Action registry | `actions/actionsMap.ts` | Maps SDUI action types to frontend handlers. |
| Redux state | `store/*` | Configuration, normalised config, loading, and global state. |
| Next config | `next.config.mjs` | Asset prefix and rewrites, including local BFF proxy. |

## Integration Notes

- The frontend calls `/auto-post-payment/bff-service/sdui/api/v1/next-node`.
- In local mode, `next.config.mjs` rewrites `/auto-post-payment/bff-service/:slug*` to `http://localhost:3001/:slug*`.
- The BFF must be running before meaningful page verification.
- Query params such as `proposal_ekey`, `policy_ekey`, `current_node`, `endorsement_type`, `origin`, and `is_new_car` influence the SDUI fetch payload.

## Session Learnings

- Dependencies were initially missing and required `npm install`.
- Dependency installation completed successfully during the session.
- The frontend server was not started before the user interruption.
- BFF startup was verified earlier in the session, but it stopped after interruption and must be restarted before frontend validation.

## Edit Guidance

- Read the route file plus `service/client/fetchConfig.ts`, `widgets/widgetsMap.tsx`, and `actions/actionsMap.ts` before changing SDUI rendering behavior.
- Keep widget changes aligned with existing widget registry conventions.
- Keep action changes aligned with existing `actions/actionsMap.ts` naming and payload patterns.
- Do not assume a frontend issue is frontend-only until the BFF `/heartbeat` and `next-node` path are reachable.
