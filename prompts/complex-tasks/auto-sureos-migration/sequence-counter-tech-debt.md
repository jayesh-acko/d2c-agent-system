# Auto Policy Sequence Counter Configuration

- **Status:** Open. No counter or rule changes are part of this item.
- **Owner:** SureOS Sequence Generator and Auto Rule Engine configuration owners.

## Current Behavior

The `auto_policy_number_generator` DMN selects a `SequenceCounter`. The
Sequence Generator returns its configured prefix, padded next value, and suffix.
Policy Service does not use the DMN's `Prefix` output to format the number.

The UAT counter `auto-policy-DCBR` was observed with prefix `DCBR`, precision
`4`, step `1`, and an empty suffix. `DCBR1013` is an example of the current
format. Sharing Maverick's prefix creates a collision risk, not evidence of a
duplicate.

## Follow-Up

1. Confirm which Auto series should use SureOS-specific prefixes. Prefer dedicated
   counters such as `auto-policy-DCBRSOS` with prefix `DCBRSOS`, rather than
   modifying shared counters. Confirm the starting value, precision, format
   compatibility, and environment scope before rollout.
2. Configure and read back the approved counters before updating the DMN's
   `SequenceCounter` outputs. Changing only `Prefix` does not change issued
   numbers.
3. Verify configuration via `GET /counters/{counter_name}/exists` and evaluate
   the DMN for the expected `SequenceCounter`. Do not call
   `GET /counters/{counter_name}` to inspect it; that allocates the next number.

Apply the new prefix to future issuance only. Do not renumber existing policies.
