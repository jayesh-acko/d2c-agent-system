# Maverick Handbook

This document is a handbook-style consolidation of the current markdown documentation in the `maverick` service repo. It is intended to be copied into Confluence or used as the source for a Confluence page.

## 1. Service Overview

Maverick is a Spring Boot service for motor insurance policy storage and post-issuance policy operations.

Its primary responsibilities are:

- policy issuance
- endorsement handling
- policy cancellation
- document generation including PDF, CIS, and NCB
- PDP action handling
- identity update propagation
- post-policy uploads and downstream sync orchestration

Maverick is a stateful service. DynamoDB is the system of record for:

- `AutoPolicy`
- `PostPolicyEvent`

The currently implemented line of business in this repo is `auto`, under `com.acko.maverick.auto.*`. Cross-cutting shared code lives under `com.acko.maverick.base_*`.

## 2. What Maverick Owns

Maverick owns policy-state persistence and operational workflows after policy creation or during lifecycle changes.

Key capabilities:

- Create fresh auto policies
- Apply policy endorsements
- Cancel issued policies
- Generate policy documents and derived documents
- Serve data for the Policy Details Page
- Process identity update events from Kafka
- Track and trigger post-policy async workflows such as IIB, Finacko, and missing-fields processing
- Expose internal admin and support endpoints

## 3. Tech Stack

| Area | Technology |
|---|---|
| Language | Java 14 |
| Runtime framework | Spring Boot 2.7.3 |
| Build | Maven (`./mvnw`) |
| Persistence | AWS DynamoDB via Spring Data DynamoDB |
| Cache | Redis via Spring Cache |
| Distributed locking | ShedLock + Redisson + Jedis |
| Inbound messaging | Kafka |
| Outbound messaging | AWS SQS |
| HTTP client | Spring `RestTemplate` |
| APIs | REST and GraphQL |
| API docs | Springdoc / Swagger UI |
| Document generation | openhtmltopdf, PDFBox, Jinjava, ZXing |
| Feature flags | GrowthBook |
| Observability | New Relic, Micrometer, Prometheus, structured logging |
| Storage / distribution | S3 + CloudFront signed URLs |

Important architectural constraint:

- Maverick does not currently use Feign, Hystrix, or Resilience4j in the checked-in code.

## 4. Architecture Overview

At a high level:

1. Clients call REST or GraphQL endpoints
2. Controllers validate and route requests
3. Services orchestrate the business workflow
4. Adapters map between request DTOs, persistence entities, and downstream models
5. Repositories / DAOs persist state in DynamoDB
6. Clients call downstream services through shared HTTP helpers
7. Kafka consumers and SQS consumers process async events

### Core layering

| Layer | Responsibility | Typical package |
|---|---|---|
| Controller | Request mapping, validation, response shaping | `auto/controller/` |
| Service | Workflow orchestration and business logic | `auto/service/`, `auto/service/impl/` |
| Adapter | Mapping between internal and external shapes | `auto/adapter/`, `auto/adapter/impl/` |
| Client | Downstream HTTP integration | `auto/client/`, `base_client/` |
| DAO / Repository | DynamoDB access | `auto/dao/`, `auto/repository/`, `base_dao/` |
| Consumer | Async ingress from Kafka / SQS | `auto/consumer/`, selected service impls |
| DTO / Entity | Wire models and persistence models | `auto/model/**` |

### Layer rules

- Controllers should not contain business logic
- Services orchestrate flows, not persistence plumbing
- Adapters own model transformation logic
- Repositories and DAOs are the only valid DynamoDB access points
- HTTP integrations should go through shared client helpers
- New cross-cutting patterns should be documented before they spread

## 5. Project Structure

Key areas in the repo:

- `src/main/java/com/acko/maverick/auto/controller/`
- `src/main/java/com/acko/maverick/auto/service/`
- `src/main/java/com/acko/maverick/auto/service/impl/`
- `src/main/java/com/acko/maverick/auto/adapter/`
- `src/main/java/com/acko/maverick/auto/adapter/impl/`
- `src/main/java/com/acko/maverick/auto/client/`
- `src/main/java/com/acko/maverick/auto/consumer/`
- `src/main/java/com/acko/maverick/auto/model/`
- `src/main/java/com/acko/maverick/base_config/`
- `src/main/java/com/acko/maverick/base_exception_handler/`
- `src/main/resources/`
- `src/main/resources/graphql/`

Application entry point:

- `MaverickApplication.java`

## 6. API Surface

Maverick exposes:

- internal REST APIs for policy issuance, updates, admin flows, and documents
- external REST APIs for policy data, PDP flows, and utility operations
- GraphQL query access for policy retrieval / filtering
- Kafka consumers for identity updates
- SQS consumers for backfill and async event completion

### Broad API families

| Family | Purpose |
|---|---|
| Internal policy APIs | Issuance, endorsement, cancellation, raw fetch, policy updates |
| Document APIs | Policy PDF, CIS, NCB, context generation, renewal info |
| External policy APIs | Client-facing policy fetch and PDP support |
| Admin APIs | Support operations, replication, Finacko retries, edit toggles |
| Upload / post-policy APIs | Upload status and post-policy event tracking |
| Utility APIs | Feature flags and auto-renewal cancellation |
| GraphQL | Filter-based policy retrieval |

### API contract conventions

For REST:

- New endpoints should follow spec-first OpenAPI documentation
- OpenAPI specs should live under `src/main/resources/openapi/<feature>.yaml`
- Global documented headers include `X-SOURCE-ID` and optionally `x-user-data`

For GraphQL:

- Schema-first approach
- Schema files live under `src/main/resources/graphql/`
- Resolver behavior should match schema definitions exactly

## 7. Error Handling

REST error handling is centralized.

Current REST error envelope:

- `ErrorResponse`

Primary fields:

- `error_code`
- `text`
- `timestamp`
- `metadata`

REST exceptions are handled centrally in `RestExceptionHandler`.

GraphQL has a separate error path and should not be documented as sharing the same runtime error envelope as REST.

Important documentation rule:

- Do not describe Maverick as using a generic `ApiResponse<T>` wrapper for errors when the actual runtime behavior is `ErrorResponse`.

## 8. Domain Model

### Storage topology

Primary persisted aggregates:

- `AutoPolicy`
- `PostPolicyEvent`

### Core entities

#### AutoPolicy

`AutoPolicy` is the main policy aggregate and typically includes:

- policy identifiers and encrypted identifiers
- plan
- insured asset
- previous policy
- user detail
- intermediary info
- policy metadata
- document metadata

#### Plan

The plan section carries:

- plan id / type / product
- premium
- tenures
- IDV and related values
- list of covers
- coupon discount aggregates
- intermediary and metadata context

#### Cover

A plan contains one or more covers. A cover may include:

- cover identifiers and versions
- effective dates
- premium
- deductible and discount values
- coupons
- selected values and accessory selections
- meta / extras

#### PostPolicyEvent

Tracks the status of async post-policy workflows such as uploads and notifications.

### Request / response DTO families

The model tree contains grouped DTO families for:

- policy issue / endorsement requests
- policy responses
- GraphQL responses
- PDP DTOs
- PDF / CIS / NCB document inputs
- event DTOs
- make-correction flows

### Domain conventions

- Field names on the wire are generally `snake_case` through explicit annotations
- DynamoDB table names are config-driven
- UTC is the default time zone for runtime behavior

## 9. Adapter Pattern

Maverick uses adapters heavily to isolate transformations between:

- request payloads
- internal entities
- downstream legacy models
- document-rendering DTOs

### Why adapters exist here

- the service persists one model shape
- downstream integrations often expect different legacy shapes
- issuance, endorsement, documents, and external systems reuse the same base data differently

### Common adapter families

- policy adapters
- response adapters
- document adapters
- cover adapters
- legacy / monolith mapping adapters

### Rules for adding adapters

- add adapters when the transformation is reusable or cross-layer
- keep controllers and services from accumulating field mapping logic
- avoid adapters for trivial one-off field copies that do not justify another abstraction

## 10. Integrations

Maverick integrates with:

- downstream HTTP services through `RestTemplate`
- AWS services such as DynamoDB, S3, SQS, STS, and CloudFront
- Kafka for inbound events
- Redis for cache and distributed locks

### HTTP integration pattern

Expected path:

1. controller
2. service
3. client helper
4. shared `RestTemplate`
5. downstream service

### Downstream service categories

Configured under `services.external.*`:

- Kong / monolith
- payments / payout
- master-service / vehicle information
- old auto-policy
- rule-validator
- endorsement orchestration
- proposal-builder
- motor-orchestrator
- document service
- template service
- firefly services
- entity / consumer / reminder services
- VMS
- Segment
- R2D2

### HTTP configuration

Timeouts and pool configuration are controlled through `custom.rest.connection.*`.

This is the standard place for:

- connect timeout
- connection request timeout
- socket timeout
- allowed timeout buckets
- pool size

### AWS integrations

#### DynamoDB

- system of record for primary entities
- accessed via repositories / DAOs only

#### S3 + CloudFront

- stores and distributes generated documents
- signed URLs are used for secure document access

#### SQS

Used for outbound async work including:

- back-fill events
- IIB uploads
- Finacko flows
- missing-fields reminders

### Kafka integrations

Inbound consumers currently focus on identity update propagation and its DLQ handling.

### Redis

Used for:

- Spring Cache
- distributed locks
- scheduler locks

### Authentication

Maverick relies on header-based auth helpers from shared auth utilities.

Common headers:

- `X-SOURCE-ID`
- `x-user-data`

## 11. Local Development Runbook

### Recommended local profile

Use `local-dev` as the preferred local startup profile.

Reason:

- required placeholders such as `segment.analytics.writeKey` and `central-auth.auto-mo.client-secret` are already present there

### Local prerequisites

- Java 14+
- Maven
- Redis on `localhost:6379`

### Start command

```bash
mvn spring-boot:run -Dspring-boot.run.arguments="--spring.profiles.active=local-dev"
```

Expected runtime signal:

- Undertow starts on port `8083`

### Troubleshooting guidance

- Prefer `local-dev` over `dev`
- If startup fails under `dev`, check for missing placeholders
- Redis must be running locally for the validated flow

## 12. Environment Configuration

Profiles currently documented:

- `local`
- `local-dev`
- `dev`
- `qa`
- `pre-prod`
- `prod`

Config is primarily carried in:

- `application.yml`
- `application-<profile>.yml`

Environment-specific behavior should live in config files, not hardcoded in service code.

## 13. Resilience and Fault Tolerance

Current repo-backed model:

- shared HTTP timeouts through `RestTemplate`
- targeted retry behavior using `spring-retry`
- async offloading to queues
- no circuit breaker framework currently in place

This means:

- failures typically fail fast based on configured timeouts
- transient retry behavior must be explicit
- any future resilience-framework migration must be planned and documented first

## 14. Planning and Execution Protocol

The repo requires a plan-first workflow for non-trivial changes.

### Mandatory planning rules

- Draft an ExecPlan before production code or multi-file changes
- Present the plan before implementation
- Wait for approval before editing
- Use explicit parallel tracks only where file overlap is absent

### When an ExecPlan is expected

Typical triggers:

- multi-file / multi-layer changes
- new integrations
- new queues or topics
- GraphQL schema changes
- broad refactors
- coordinated config + code changes
- multi-agent work

### ExecPlan contents

A proper ExecPlan should include:

- goal
- context
- scope
- plan of work
- validation and acceptance
- risks and mitigations
- progress
- decision log
- surprises and discoveries

## 15. Testing, CI, and PR Expectations

### Local verification expectations

Typical expectations before merge:

- compile succeeds
- relevant tests pass
- affected flows are validated
- no secret or hardcoded environment leaks

### PR checklist expectations

The current PR template expects:

- clear description of what changed and why
- explicit risk assessment
- testing notes
- local build/test confirmation
- documentation sync when structural or contract changes occur

### Documentation sync expectations

Structural or convention changes should update the relevant docs in the same PR.

## 16. Documentation Maintenance Rules

The repo treats in-repo docs as the primary source of truth.

### Why this matters

- stale docs mislead both humans and AI agents
- architecture and workflow drift creates bad suggestions and onboarding friction

### Update mapping principles

Examples:

- new downstream integration → update integration spec and config
- new entity or enum category → update domain model spec
- new API contract → update API contract spec
- architecture or stack change → update README and architecture spec
- workflow or conventions change → update agent / workflow docs

### When docs do not need updates

Usually not needed for:

- routine bug fixes
- single small endpoint additions within established patterns
- adding tests only
- small local refactors with no contract change

### Source of truth rule

- repo docs should be authoritative
- tool-specific docs should stay thin and point to the main repo docs
- avoid duplicate conventions across multiple instruction files

## 17. Workflow and Branching Conventions

Current documented workflow principles:

- do not start implementation on the current branch by default
- work should happen on a task branch
- branch naming and commit conventions should follow the active repo rules
- structural doc updates belong in the same PR as the code change

Commit-message guidance currently references a JIRA-key-based check through `commit-msg-checker.sh`.

## 18. Confluence Migration Notes

If this document is copied into Confluence, recommended page split options are:

### Single-page option

Use this file as one handbook page with section anchors for:

- architecture
- domain model
- integrations
- development workflow
- runbook

### Multi-page option

Split this file into:

1. Overview
2. Architecture
3. APIs and integrations
4. Domain model
5. Local development and operations
6. Documentation and workflow governance

## 19. Source Documents Used

This handbook was built from the following `maverick` repo documents as they existed at generation time:

- `README.md`
- `LOCAL_DEV_SERVER_RUNBOOK.md`
- `specs/PLANS.md`
- `specs/adapter-pattern.md`
- `specs/api-contracts.md`
- `specs/architecture.md`
- `specs/domain-model.md`
- `specs/integrations.md`
- `specs/maintaining-docs.md`
- `.github/pull_request_template.md`

This is a derived handbook, not a new source of truth. The source of truth remains the original files in the `maverick` repository.
