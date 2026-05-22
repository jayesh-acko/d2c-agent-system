# Auto Endorsement Migration To HJM

## Goal

Plan the migration of the current auto `endorsement-orchestration` flow into a Health Journey Management style orchestration model.

The target direction is:

- current: auto `endorsement-orchestration` owns the auto endorsement lifecycle through a Spring State Machine.
- target: HJM becomes the journey orchestration layer for auto endorsement, using node/resolver style orchestration similar to health SureOS endorsement.

This task is not to migrate health HJM into auto endorsement-orchestration.

## Source Repositories

- Auto endorsement orchestrator: `/Users/jayesh.mali/repos/endorsement-orchestration`
- Auto verification service: `/Users/jayesh.mali/repos/endorsement-verification-service`
- Auto post-payment frontend/journey clients: `/Users/jayesh.mali/repos/auto-post-payment-service`
- Auto rule validation: `/Users/jayesh.mali/repos/rule-validator`
- Health HJM reference: `/Users/jayesh.mali/repos/sureos/health-journey-management`
- Health endorsement service reference: `/Users/jayesh.mali/repos/sureos/endorsement-service`

## Key Reference Files

Auto endorsement-orchestration:

- `src/main/java/com/acko/orchestration/controller/EndorsementController.java`
- `src/main/java/com/acko/orchestration/service/impl/AutoEndorsementWorkflowStepImpl.java`
- `src/main/java/com/acko/orchestration/external/impl/RuleEngineServiceImpl.java`
- `src/main/java/com/acko/orchestration/statemachine/actions/RuleValidation.java`
- `src/main/java/com/acko/orchestration/statemachine/actions/ComputeSideEffects.java`
- `src/main/java/com/acko/orchestration/statemachine/actions/InitializeVerification.java`
- `src/main/java/com/acko/orchestration/statemachine/actions/payment/UpdatePremium.java`
- `src/main/java/com/acko/orchestration/statemachine/actions/payment/CreatePaymentOrder.java`
- `src/main/java/com/acko/orchestration/statemachine/actions/policy/InitiateIssuePolicy.java`
- `src/main/resources/stateData.json`
- `src/main/resources/stateflow.uml`
- `src/main/resources/stateflow_v2.uml`

Health HJM reference:

- `src/main/java/com/acko/health/journey/v2/JMController.java`
- `src/main/java/com/acko/health/journey/v2/service/JourneyProcessor.java`
- `src/main/java/com/acko/health/journey/v2/service/ProcessExecuter/ExecuteBo.java`
- `src/main/java/com/acko/health/journey/v2/service/ProcessExecuter/RuleExecuter.java`
- `src/main/resources/node_configs/prod/endorsement.json`
- `src/main/resources/node_configs/prod/endorsement_cart.json`

## Current Auto Endorsement-Orchestration Flow

Auto endorsement-orchestration is a domain lifecycle orchestrator.

It exposes explicit lifecycle APIs:

- `POST /endorsement/` initializes an endorsement context for a policy.
- `POST /endorsement/{proposalId}/validation` runs rule validation.
- `POST /endorsement/{proposalId}/confirmation` saves confirmed endorsement changes.
- `PATCH /endorsement/{proposalId}/document` updates uploaded document details.
- `POST /endorsement/{proposalId}/finalization` freezes/finalizes the endorsement.
- `GET /endorsement/{proposalId}/status` hydrates current state.
- `DELETE /endorsement/{proposalId}` cancels the endorsement.
- Payment, payout, refund, backfill, and verification callbacks resume the state machine.

The core flow is:

1. Initialize endorsement for a policy.
2. Check whether endorsement/edit is allowed.
3. Create and persist `EndorsementStateContext`.
4. Run rule-validator.
5. Classify rule result as `ALLOWED`, `ALLOWED_WITH_CONDITIONS`, or `DENIED`.
6. If denied, reject the requested endorsement.
7. If allowed with conditions, collect verification details and route to customer/advisor document or maker-checker flows.
8. Save confirmed endorsement changes.
9. Freeze the endorsement.
10. Calculate side effects and premium delta.
11. Route to payment, payout, refund, or no-transaction path.
12. Wait for payment/payout/refund callbacks where required.
13. Trigger policy issuance.
14. Wait for policy/backfill completion.
15. Mark the endorsement complete.

The state machine owns durable lifecycle states such as:

- `IN_PROGRESS`
- `VALIDATION_INIT`
- `VALIDATION_ACCEPTED`
- `VALIDATION_ALLOWED_WITH_CONDITION`
- `VALIDATION_CUSTOMER_PENDING`
- `VALIDATION_ADVISOR_PENDING`
- `FREEZE`
- `INIT_VERIFICATION`
- `VERIFICATION_PENDING`
- `DOCUMENT_RE_UPLOAD`
- `VERIFICATION_ACCEPTED`
- `VERIFICATION_REJECTED`
- `PAYMENT_INIT`
- `PAYMENT_STATUS_AWAITED`
- `PAYMENT_DONE`
- `PAYOUT_DATA_INIT`
- `PAYOUT_DATA_VERIFICATION`
- `PAYOUT_DATA_COLLECTED`
- `CREATE_REFUND_TO_SOURCE`
- `POLICY_READY`
- `POLICY_ISSUED`
- `REFUND_INIT`
- `REFUND_DONE`
- `BACKFILL_AWAITED`
- `COMPLETED`
- `CANCELLED`

## Current Health HJM Endorsement Flow

Health HJM is a journey orchestration shell around SureOS services.

It exposes generic journey APIs such as:

- `/health/journey/api/v2/next-step`

The caller sends the current node and input data. HJM loads the node config, runs configured resolvers, calls downstream services, transforms request/response payloads, and decides the next node.

For health endorsement, HJM currently:

1. Gets or creates journey input data.
2. Fetches related policies for endorsement.
3. Calls endorsement service for eligible policies.
4. Fetches endorsement history.
5. Fetches or creates cloned proposals.
6. Builds merged endorsement proposal views.
7. Calls endorsement service with `rule-engine-id=endorsement_dependencies`.
8. Executes endorsement request or delta calculation.
9. Updates cloned proposal objects.
10. Creates order/payment-plan/payment-link where required.
11. Calls endorsement checkout.
12. Routes the journey to success, pending premium, payment, or review nodes.

HJM mostly coordinates services. It does not deeply own the endorsement lifecycle in the same way the auto state machine does.

## Architecture Differences

| Area | Current auto endorsement-orchestration | Health HJM reference |
|---|---|---|
| Flow model | Spring State Machine | JSON node/resolver config |
| API model | Explicit lifecycle endpoints | Generic `next-step` endpoint |
| State ownership | Orchestrator owns durable endorsement lifecycle state | HJM owns journey/input progression; domain state is spread across downstream services |
| Rule handling | Calls rule-validator directly and stores validation response | Passes rule ids to endorsement/rule services through resolver configs |
| Verification | First-class state machine branch | Not a central HJM lifecycle concern in the health flow |
| Payment/refund | Explicit state machine states and webhook transitions | Resolver-driven order/payment/checkout calls |
| Recovery | State machine can resume from durable states | Requires explicit persisted context and node hydration design |
| Transition safety | Guards enforce valid state transitions | Config rules route next node but need separate lifecycle validation if used for auto |

## Target HJM-Style Auto Flow

A target HJM-style auto endorsement flow can be modeled as nodes/resolvers:

1. `hydrate_policy:auto_endorsement`
   - Fetch policy.
   - Check whether endorsement/edit is allowed.
   - Create journey input/context.

2. `validate_endorsement:auto_endorsement`
   - Call rule-validator.
   - Persist validation result.
   - Return `ALLOWED`, `ALLOWED_WITH_CONDITIONS`, or `DENIED`.

3. `validation_result:auto_endorsement`
   - `DENIED` -> rejection node.
   - `ALLOWED` -> confirmation/finalization path.
   - `ALLOWED_WITH_CONDITIONS` -> document/verification path.

4. `document_upload:auto_endorsement`
   - Collect required documents.
   - Upload documents.
   - Call verification service.

5. `verification_status:auto_endorsement`
   - Pending -> pending node.
   - Reupload required -> document reupload node.
   - Rejected -> rejected/cancel/refund path.
   - Accepted -> finalization path.

6. `confirm_endorsement:auto_endorsement`
   - Persist selected endorsement changes.
   - Preserve initiator and verification metadata.

7. `finalize:auto_endorsement`
   - Freeze the endorsement.
   - Calculate side effects.
   - Calculate premium delta.

8. `financial_check:auto_endorsement`
   - Positive delta -> payment node.
   - Negative delta -> payout/refund node.
   - Zero delta -> issue policy node.
   - Special cancellation/refund paths remain explicit.

9. `payment_status:auto_endorsement`
   - Create payment order.
   - Hydrate payment status.
   - Resume on payment callback or polling.

10. `refund_or_payout_status:auto_endorsement`
    - Create refund/payout request.
    - Resume on status update.

11. `issue_policy:auto_endorsement`
    - Call auto policy issuance.
    - Persist issued policy details.

12. `backfill:auto_endorsement`
    - Wait for policy/backfill completion.
    - Move to completed node.

## Business Flow Differences To Preserve

Auto business behavior that must survive the migration:

- Rule result triage:
  - `ALLOWED`
  - `ALLOWED_WITH_CONDITIONS`
  - `DENIED`
- Conditional verification:
  - document upload
  - OCR/doc insight
  - context matcher
  - advisor/customer pending states
  - document reupload
  - verification accepted/rejected
- Financial branching:
  - payment collection
  - payout
  - refund to source
  - rejected refund after cancellation or verification rejection
- Policy lifecycle:
  - finalization/freeze before issuance
  - policy issuance trigger
  - backfill awaited/completed
- Operational recovery:
  - webhook resume
  - scheduled payment/refund sync
  - stale pending endorsement cancellation
  - active endorsement cancellation when a new endorsement starts

## Migration Design Decisions

Before implementation, decide these explicitly:

1. Where will durable auto endorsement context live after migration?
   - HJM input-data capture only may not be enough.
   - A dedicated auto endorsement context store may still be needed.

2. Who owns state transition validation?
   - HJM config can route next pages.
   - Auto still needs invalid-transition protection equivalent to state-machine guards.

3. Who owns webhook resume?
   - Payment, payout, refund, verification, and backfill callbacks cannot depend only on a browser-driven `next-step`.

4. Who owns cron/recovery behavior?
   - Pending endorsement cancellation, payment/refund sync, and reminder jobs need an owner.

5. How will existing frontend APIs map?
   - Current clients call `/policy-management/endorsement-orchestrator/api/v1/endorsement/...`.
   - Either preserve these as compatibility endpoints or migrate clients to HJM journey APIs in phases.

6. How will rule-validator outputs map to HJM nodes?
   - `DENIED`, `ALLOWED`, and `ALLOWED_WITH_CONDITIONS` must map deterministically.
   - Conditions must preserve verification handler requirements.

7. How will idempotency be handled?
   - Payment creation, refund creation, policy issuance, and document verification requests must be idempotent.

## Recommended Migration Shape

Do not directly convert every state machine state into a UI node.

Prefer this split:

- HJM owns user/advisor journey orchestration and next-node routing.
- Domain services continue owning durable business facts:
  - rule validation result
  - verification tasks
  - payment/refund/payout records
  - policy issuance status
  - endorsement context/state
- HJM nodes hydrate and advance the journey from those durable facts.

This makes HJM the journey coordinator without losing the lifecycle guarantees currently provided by auto endorsement-orchestration.

## Validation Expectations

For implementation planning, verify:

- Existing auto endorsement APIs and frontend callers.
- State machine states and guards used in `stateData.json`.
- Which states are user-visible versus backend-only recovery states.
- Rule-validator request/response contract.
- Verification service callback and task model.
- Payment/refund/payout webhook contracts.
- Policy issuance and backfill contracts.
- Health HJM resolver capabilities for async, retry, error redirects, and persisted input data.

## Non-Goals

- Do not migrate health endorsement into auto endorsement-orchestration.
- Do not remove auto verification behavior.
- Do not weaken transition validation by relying only on UI page order.
- Do not make payment/refund/policy issuance browser-session dependent.
- Do not bypass existing rule-validator decisions.
