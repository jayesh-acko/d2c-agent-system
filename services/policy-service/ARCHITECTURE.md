# policy-service Architecture

## Responsibility

`policy-service` coordinates SureOS policy creation and lookup flows. It exposes controller APIs,
maps proposal payloads into policy-oriented structures, calls SureOS downstream services, and
maintains read or presentation paths for policy details where applicable.

This file records durable architecture facts for future Codex routing. The source of truth is the
owning repository at `/Users/jayesh.mali/repos/sureos/policy-service`.

## Runtime

- language/framework: Java, Spring Boot
- package/build tool: Maven
- owning repo: `/Users/jayesh.mali/repos/sureos/policy-service`
- primary config: `src/main/resources/application.yaml`

## Module Map

| Area | Path | Purpose |
|---|---|---|
| API layer | `src/main/java/com/acko/policy_service/controller/` | Policy controller routes, including V2 policy APIs. |
| service/business layer | `src/main/java/com/acko/policy_service/service/` | Orchestrates policy create and lookup flows. |
| clients/integrations | `src/main/java/com/acko/policy_service/client/` | Feign clients for SureOS policy/search/rule-engine/sequence and Proposal service calls. |
| mappers | `src/main/java/com/acko/policy_service/mapper/` | Maps proposals into downstream payloads and policy configuration. |
| utilities | `src/main/java/com/acko/policy_service/util/` | Shared policy helpers such as V2 policy-number generation. |
| config | `src/main/resources/application.yaml` | Runtime endpoints, token-client selection, and SureOS DMN keys. |

## Main Flows

### V2 Auto Policy Create

Entrypoint: `POST /api/v2/policy/create` in `PolicyControllerV2`.

```mermaid
sequenceDiagram
    participant Client
    participant PolicyService as policy-service
    participant RuleEngine as health-rule-engine
    participant Sequence as SureOS sequence service
    participant Proposal as Proposal service
    participant SureOS as SureOS policy service

    Client->>PolicyService: POST /api/v2/policy/create
    PolicyService->>RuleEngine: Evaluate auto_policy_number_generator
    RuleEngine-->>PolicyService: SequenceCounter
    PolicyService->>Sequence: Generate policy number
    Sequence-->>PolicyService: Policy number
    PolicyService->>Proposal: Update mapped proposal with x-client
    PolicyService->>Proposal: Set status=locked, stage=payment_successful
    PolicyService->>SureOS: Create policy from updated proposal
    SureOS-->>PolicyService: Policy output
    PolicyService-->>Client: Policy output
```

1. `PolicyServiceV2.createPolicy(...)` receives a `ProposalOutput`.
2. `PolicyUtilV2.getPolicyNumber(...)` builds the auto policy-number request through
   `RuleEngineMapperV2`.
3. The request sent to health rule engine contains `package_id` and `intermediary_id`.
4. Health rule engine evaluates DMN `auto_policy_number_generator` and returns a sequence counter.
5. SureOS sequence service generates the policy number; V2 appends `/00` when the generated value
   does not already contain a version suffix.
6. `MultiPolicyMapperV2.applyMultiPolicyConfig(...)` applies policy mapping on the proposal:
   header policy dates/status, policy number mapping per plan, order plan references, active insured
   status, and plan start/end dates.
7. `ProposalClient` updates the proposal using the incoming `x-client` header.
8. `ProposalClient` updates proposal status to `locked` and stage to `payment_successful`.
9. `SureOSPolicyClient.createPolicy(...)` creates the policy in SureOS from the updated proposal.

### V2 Policy Details

Entrypoint: `GET /api/v2/policy/details`.

This route delegates to `PolicyServiceV2.getPolicyDetails(...)`, which uses the SureOS search
client and transforms matching policy output into auto policy response objects.

## External Dependencies

| Dependency | Direction | Purpose | Config |
|---|---|---|---|
| SureOS policy service | outbound | Create policies after V2 proposal mapping and proposal state locking. | SureOS client configuration in `application.yaml`. |
| SureOS search service | outbound | Fetch policy data for V2 policy details. | SureOS search client configuration in `application.yaml`. |
| health-rule-engine | outbound | Evaluate `auto_policy_number_generator` for auto policy-number sequence selection. | `sure-os.health-rule-engine.auto-policy-number-generator-dmn`. |
| SureOS sequence service | outbound | Generate the concrete policy number from the rule-engine sequence counter. | SureOS sequence client configuration in `application.yaml`. |
| Proposal service | outbound | Persist mapped proposal payload and move proposal status/stage before SureOS create. | `acko.proposal-client.url`; requests use `x-client`. |
| SureOS token service | outbound | Selects token client by request header. | `sure-os.token.client-header-name: x-client`; `sure-os.token.clients.*`. |

## API Contracts

| Method | Route | Purpose |
|---|---|---|
| `POST` | `/api/v2/policy/create` | Generate auto policy number, apply V2 multi-policy config, lock proposal, then create policy in SureOS. |
| `GET` | `/api/v2/policy/details` | Fetch and transform V2 policy details. |

## State Transitions

- V2 create updates the Proposal service with the mapped proposal before policy creation.
- V2 create then locks the proposal with `status=locked` and `stage=payment_successful`.
- The `x-client` request header is propagated to Proposal service update/status calls and is also
  the configured SureOS token-client selector.

## Runtime Config

| Key | Purpose |
|---|---|
| `sure-os.health-rule-engine.auto-policy-number-generator-dmn` | DMN key for auto policy-number generation; current value is `auto_policy_number_generator`. |
| `sure-os.token.client-header-name` | Header used for SureOS token-client selection; V2 auto flow expects `x-client`. |
| `sure-os.token.clients.health` | Token client configuration for health flows. |
| `sure-os.token.clients.auto` | Token client configuration for auto flows. |

## Invariants

- V2 policy creation must generate and apply the auto policy number before calling SureOS create.
- Proposal state must be updated to `locked` and `payment_successful` before SureOS create is
  invoked in the V2 auto flow.
- For V2 auto flows, use `x-client` instead of the older `client-id` header when selecting the token
  client and updating Proposal service.
- Keep V2 create behavior separate from the legacy create flow unless a task explicitly asks to
  merge side effects or contracts.

## Common Change Areas

| Change type | Start here | Notes |
|---|---|---|
| Change V2 routes | `PolicyControllerV2` | Keep `/api/v2/policy` as the V2 base route unless the API contract is intentionally migrated. |
| Change V2 create orchestration | `PolicyServiceV2` | Re-check Rule Engine, sequence service, Proposal service, and SureOS create ordering. |
| Change policy-number generation | `PolicyUtilV2`, `RuleEngineMapperV2` | Preserve DMN payload keys `package_id` and `intermediary_id` unless the DMN contract changes. |
| Change multi-policy mapping | `MultiPolicyMapperV2` | Verify proposal header, plan, order, policy mapping, and insured mapping expectations. |
| Change token routing | `application.yaml` and token config classes | Confirm all environments use the same header name and client map shape. |
