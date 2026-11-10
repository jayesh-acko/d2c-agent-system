# Rule Validator Overview

## Purpose

Rule Validator evaluates Auto endorsement eligibility using policy, claims, endorsement-history
and rule context. Its source of truth is the local repository at
`/Users/jayesh.mali/repos/rule-validator`.

## UAT service routes

These are UAT-only service base URLs. Rule Validator currently consumes Workflow Executor and
Endorsement Service; the remaining URLs are retained here as cross-service routing references.

| Service | UAT base URL |
| --- | --- |
| Consumer Service | `http://auto-consumer-service-uat.internal.ackodev.com` |
| Endorsement Service | `http://auto-endorsement-service-uat.internal.ackodev.com` |
| Health Data Collection Service | `http://auto-health-data-collection-service-uat.internal.ackodev.com` |
| Order Service | `http://auto-order-service-uat.internal.ackodev.com` |
| Policy Service | `http://auto-policy-service-uat.internal.ackodev.com` |
| Proposal Service | `http://auto-proposal-service-uat.internal.ackodev.com` |
| Workflow Executor | `http://auto-workflow-executer-service-uat.internal.ackodev.com` |

## UAT configuration

`src/main/resources/application-pre-prod.yml` is the UAT-aligned Rule Validator profile. It
defines direct UAT routes for `config.services.workflow-executor.url` and
`config.services.sureos-endorsement-service.url`; other profiles retain their own configuration.
