# Policy Response Transformer

## Goal

Use the sample Maverick and SureOS policy payloads to design or verify transformations between SureOS policy search responses and the auto policy response shape expected by downstream consumers.

## Target Repo

- owning repo: `/Users/jayesh.mali/repos/sureos/health-data-collection-service`
- related service overview: `/Users/jayesh.mali/repos/d2c-agent-system/services/health-data-collection-service/AGENTS.md`

## Inputs

- Maverick sample response: `samples/maverick-policy-response.json`
- SureOS sample response: `samples/sureos-policy-response.json`

## Requirements

- Compare field availability between Maverick and SureOS payloads before mapping.
- Preserve known output contracts already documented for `health-data-collection-service`.
- Leave fields null or omitted when SureOS does not provide a reliable source.
- Add focused tests for any new mapping or enrichment behavior.
- Avoid adding dependencies only to read these samples.

## Verification

Use focused tests for the modified service area. For data collection auto procedures, start with:

```bash
JAVA_HOME=/Users/jayesh.mali/Library/Java/JavaVirtualMachines/ms-17.0.16/Contents/Home \
mvn -Dtest=ActivePoliciesByRegistrationNumberProcedureTest,PolicyIssuedForPaymentIdProcedureTest,PolicyIssuedForProposalIdProcedureTest,ValidUserEnrichmentProcedureTest,FireflyPiEnrichmentProcedureTest,PaymentDataEnrichmentProcedureTest test
```

Also run:

```bash
git diff --check
```

## Notes

The sample files originated from `/Users/jayesh.mali/repos/prompt` and were moved here so long task prompts and supporting payloads are discoverable from `d2c-agent-system`.
