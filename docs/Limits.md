# Scope and cost

For n total rules across both inputs, comparison inspects at most 2n + 1 candidate entries including duplicates. Each evaluation scans at most n rules. With constant-cost integer comparisons this takes O(n²) time and O(n) auxiliary storage. Lint and pruning repeat comparison for at most n deletions, giving O(n³) time. Arbitrary-precision arithmetic also depends on bit length. Large rule sets can exhaust time or recursion space.

This implementation targets offline review of modest configuration files. Its model has one natural-number input and no clock, sensor history, hysteresis or missing readings. Signed and fractional measurements require an explicit encoding. Extending the rule language with parity or state would require a new coverage argument.

Pruning preserves labels and does not increase rule count. There is no claim of globally minimal size, stable rule identifiers or preservation of diagnostics. Unknown JSON fields may be discarded. Compare parsed labels only. Keep the originals.

The exhaustive cross-check generates all lists of length zero through two over six rules, with two possible defaults. There are 86 policies. The reverse-fold interpreter checks readings 0, 1 and 2 since every interval in that test universe ends by 2. This finite experiment supplements the general proofs.
