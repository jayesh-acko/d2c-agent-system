# health-data-collection-service Agent Guide

## Purpose

`health-data-collection-service` enriches health and auto workflow context through DMN-driven data-collection procedures. Auto enrichments are selected with `x-client: auto` and rules from `data_enrich_rule_auto1`.

## Source Of Truth

- repo path: `/Users/jayesh.mali/repos/sureos/health-data-collection-service`
- latest branch used for auto enrichment work: `HLB-7401/data-collection-setup`
- latest referenced commit: `2262e419 HLB-7401 Add auto data collection enrichments`
- framework/runtime: Java 17, Spring Boot 3.2.3, Maven
- service-local docs: `README.md` currently contains Kubernetes and Jenkins links; no service-local `AGENTS.md` was present during HLB-7401.

## Local Run Notes

Run from the service repo root:

```bash
JAVA_HOME=/Users/jayesh.mali/Library/Java/JavaVirtualMachines/ms-17.0.16/Contents/Home \
mvn spring-boot:run \
  -Dspring-boot.run.profiles=local \
  -Dspring-boot.run.arguments="--spring.data.mongodb.database=declarations-uat"
```

Important local setup details:

- `local` profile reads secrets from `.build/envs/local/secrets.json`.
- The local secrets file seen during HLB-7401 had `mongodbCredentials.dbname = declarations-uat`.
- The `local` profile default DB was changed to `declarations-uat` in this branch; if a different branch still defaults to `declarations`, override with `--spring.data.mongodb.database=declarations-uat`.
- Zeebe `localhost:26500` connection refused logs are expected when Zeebe is not running locally and did not block the HTTP enrich API during verification.
- Internal ACKO hosts may require running commands outside Codex network sandbox or from the normal developer shell.

## Auto Procedure Pattern

Auto data collection procedures are wired through the DMN rule file and invoked by `DataEnrichmentService`.

To add a procedure:

1. Add constants in `src/main/java/com/acko/datacollection/constants/AutoConstants.java` for requested/input/output field names.
2. Add any needed Feign client under `src/main/java/com/acko/datacollection/client` or `client/auto`.
3. Add DTOs under `src/main/java/com/acko/datacollection/dto/auto`.
4. Implement `DataEnrichmentProcedure` under `src/main/java/com/acko/datacollection/procedures/Auto`.
5. Add a rule to `src/main/resources/rules/data_enrich_rule_auto1.xml` with:
   - input rule: `list contains(fields, "<requested_field>")`
   - method: `"PROCEDURE_INVOCATION"`
   - input JOLT mapping from request context to procedure input
   - output JOLT mapping from procedure output to enriched context
   - config JSON with `qualified_class` and `method`
6. Add focused unit tests under `src/test/java/com/acko/datacollection/procedures/Auto`.
7. Validate with `xmllint --noout src/main/resources/rules/data_enrich_rule_auto1.xml`, `git diff --check`, and focused Maven tests.

Keep procedure output maps non-empty for no-data cases whenever the DMN output transform expects a field. Returning `{}` causes `DataEnrichmentService` to fail with `output is empty after output transformation`.

## HLB-7401 Auto Enrichments

The HLB-7401 implementation added these auto enrichments:

| Requested field | Procedure | Data source | Output contract |
|---|---|---|---|
| `active_policy_by_reg_number` | `ActivePoliciesByRegistrationNumberProcedure` | Maverick `POST /internal/api/v2/policies/get-policy` with `registrationNumber` | boolean `true` when at least one `VALID` policy exists, otherwise `false` |
| `is_policy_issued_for_payment_id` | `PolicyIssuedForPaymentIdProcedure` | Maverick get-policy with `paymentId` | boolean |
| `is_policy_issued_for_proposal_id` | `PolicyIssuedForProposalIdProcedure` | Maverick get-policy with `issuePolicyProposalId` and `endorsePolicyProposalId` | boolean |
| `is_valid_user` | `ValidUserEnrichmentProcedure` | Auto entity service user lookup | boolean |
| `pi_data` | `FireflyPiEnrichmentProcedure` | Firefly PI `/firefly-pi/vehicle-pi` | object in `enriched_context`; result value suppressed |
| `payment_data` | `PaymentDataEnrichmentProcedure` | Payment service `/payments/{paymentId}/verify/v2` | object in `enriched_context`; result value suppressed |

`DataEnrichmentService` suppresses result `value` for `pi_data` and `payment_data` while still merging them into `enriched_context`.

## Maverick Client Notes

- Existing `AutoMaverickServiceClient` was reused.
- The active endpoint confirmed in Maverick is `POST /internal/api/v2/policies/get-policy`.
- The older `GET /api/v1/policies?phone_number=...` route was found inactive in Maverick during this work.
- `MaverickPolicySearchRequest` pins camel-case JSON names with `@JsonProperty` because global snake-case serialization can otherwise send `registration_number`; Maverick expects `registrationNumber`.

## Verification Recipes

Focused tests used for HLB-7401:

```bash
JAVA_HOME=/Users/jayesh.mali/Library/Java/JavaVirtualMachines/ms-17.0.16/Contents/Home \
mvn -Dtest=ActivePoliciesByRegistrationNumberProcedureTest,PolicyIssuedForPaymentIdProcedureTest,PolicyIssuedForProposalIdProcedureTest,ValidUserEnrichmentProcedureTest,FireflyPiEnrichmentProcedureTest,PaymentDataEnrichmentProcedureTest test
```

Smoke test for active policy:

```bash
curl --location 'http://127.0.0.1:5013/api/v1/data-collection/enrich?fast_failure=true' \
  --header 'Content-Type: application/json' \
  --header 'directory-location: /acko/health/Health_uat' \
  --header 'x-client: auto' \
  --data '{"requested_fields":["active_policy_by_reg_number"],"context":{"registration_number":"KA09FY2387"}}'
```

Expected shape:

```json
{
  "enriched_context": {
    "active_policy_by_reg_number": true,
    "registration_number": "KA09FY2387"
  },
  "result": [
    {
      "field": "active_policy_by_reg_number",
      "value": true,
      "status": {
        "status": "SUCCESS"
      }
    }
  ]
}
```

No-policy registrations should return `active_policy_by_reg_number: false`, not an empty string or transformation failure.

## Known Test Notes

During HLB-7401, the focused auto enrichment tests passed. Full `mvn test` still had unrelated existing failures in broader tests such as `PincodeServiceabilityEnrichmentProcedureTest`, `PolicyCountEnrichmentProcedureTest`, `UserTagsEnrichmentProcedureTest`, and `RuleEngineServiceTest`.

Avoid Mockito inline in new lightweight procedure tests when a simple fake client is enough; Microsoft Java 17 on macOS failed to self-attach ByteBuddy in this repo.
