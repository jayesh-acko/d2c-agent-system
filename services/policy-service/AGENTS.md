# policy-service Agent Guide

## Purpose

`policy-service` owns SureOS policy creation, lookup, endorsement, and policy presentation flows.
This d2c-agent-system entry is a lightweight service map for Codex context loading; the owning
repository remains the source of truth for implementation and service-local documentation.

## Source Of Truth

- repo path: `/Users/jayesh.mali/repos/sureos/policy-service`
- service architecture summary: `services/policy-service/ARCHITECTURE.md`
- owning repo docs: `/Users/jayesh.mali/repos/sureos/policy-service/README.md`

## Context Loading

Before changing or reviewing this service:

1. Read this file.
2. Read `services/policy-service/ARCHITECTURE.md`.
3. Read the owning repo README and any service-local docs that exist.
4. Inspect the actual code paths in `/Users/jayesh.mali/repos/sureos/policy-service`.

## Edit Boundaries

- Keep detailed service behavior in the owning repo when explicitly requested.
- Use this folder for high-level architecture facts and routing hints that help future Codex
  sessions find the right code path.
- Do not edit `/Users/jayesh.mali/repos/sureos/policy-service` from an architecture-sync task
  unless the user explicitly asks for service-local changes.
