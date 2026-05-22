---
name: add-api-endpoint
description: Add a new API endpoint to any service with correct layering, contracts, and validation. Use this skill whenever the user wants to add a REST endpoint, GraphQL query/mutation, route, controller action, or any externally reachable API surface — regardless of framework (Spring Boot, Django, Magento, etc.).
version: v1
---

# Skill: add-api-endpoint

## Purpose

Provide the shared skeleton for adding a new API endpoint without duplicating the same intent,
contract, and validation rules across services.

## When To Use

Use when a service needs a new externally reachable endpoint and the change is larger than a
pure config tweak or enum addition.

## Dependencies

### Required

- service `ARCHITECTURE.md`

### Contextual

- service generated schema or route references
- service product-spec or design docs when the endpoint touches business-critical behavior

## Inputs

- endpoint intent
- owning service and domain
- request/response contract
- whether the change introduces new persisted data
- relevant authentication and external-contract requirements

## Steps

1. Define the endpoint intent.
   Identify the user-facing purpose, the owning resource, the HTTP method, and what existing
   flow must not break.
2. Confirm ownership.
   Make sure the endpoint belongs in the selected service rather than a shared workflow, route
   config, or another repo.
3. Follow the service-specific layer order.
   Each service must document its framework and layer sequence. Reuse existing controller/service
   patterns instead of inventing a new one.
4. Define request and response contracts.
   Create explicit DTO or serializer boundaries. Do not expose raw persistence models or internal
   entity fields directly.
5. Add validation and persistence rules.
   Validate inputs, foreign-key-like references, and business preconditions before writes. If the
   endpoint adds or changes persisted data, ensure migration compatibility and invariant safety.
6. Keep logic in the right layer.
   Controllers or views route requests; services own business logic; repositories or data access
   own queries only.
7. Handle side effects safely.
   Async dispatch, communication, cache invalidation, and publishing must follow service/domain
   invariants and must not bypass designated service workflows.
8. Validate compatibility.
   Confirm no contract-breaking response changes, unsafe state transitions, or missing migration /
   schema steps.

## Validation

- endpoint purpose is clear and owned by the correct service
- service-specific layer order was followed
- request and response boundaries are explicit
- business logic is not embedded in controller/view code
- persistence or state changes respect shared invariants
- no internal entity shape leaks through the API surface

## Do Not

- do not duplicate framework-specific layer order in `core`
- do not expose raw entities or internal persistence state directly
- do not add endpoint logic to the wrong layer
- do not bypass migrations, state-transition rules, or async invariants
