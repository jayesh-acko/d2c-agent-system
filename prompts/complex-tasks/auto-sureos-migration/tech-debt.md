# SureOS Migration Tech Debt

1. **Open: Add `SOS` to Auto policy-number prefixes.** The current example,
   `DCBR1013`, uses the `DCBR` prefix. Append `SOS` to the prefix so new
   SureOS issuances use `DCBRSOS` without sharing Maverick's numbering
   namespace. Do not renumber existing policies. See
   [sequence counter configuration](sequence-counter-tech-debt.md) for the
   future rollout and verification steps.
