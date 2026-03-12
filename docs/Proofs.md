# From infinitely many readings to a finite decision

For two policies, collect zero and every lower and upper endpoint in both lists. Order and duplicates do not affect the result. For the example the distinct candidates are 0, 700, 850, 851 and 1001.

1. [Coverage](../Pulse/Cover.lean). For each reading x there exists a candidate y at or below it with exactly the same comparisons against every endpoint. Induct on the list of cuts. When inserting a cut between the old representative and x, promote the cut to the new representative. Zero handles the empty list.
2. [Stability](../Pulse/Stability.lean). A band tests two comparisons. If those agree at x and y, induction over the rules preserves the first matching result, including the fallback.
3. [Equivalence](../Pulse/Compare.lean). Restrict the combined cut condition to each policy. Transport the two results at y back to x. This gives the reverse implication in `finite_iff`. The forward test is executable through `equivalent_iff`.
4. [Minimality](../Pulse/Witness.lean). Filter the candidates to disagreements. The [minimum selector](../Pulse/Minimum.lean) proves membership and a lower bound. Every possible disagreement at x has a candidate disagreement y ≤ x. Hence the minimum candidate m satisfies m ≤ y ≤ x. This last inequality is what makes the result globally minimal.
5. [Removal](../Pulse/Redundancy.lean). List indices whose single deletion preserves every result. Matching a rule is compatible with redundancy when another rule produces the same output.
6. [Pruning](../Pulse/Prune.lean). Traverse backwards, reconsidering each deletion against the current policy. Transitivity gives `prune_safe`. A separate induction proves `prune_size`.

## Try to break the argument

If zero is omitted, two empty lists with different fallback values have no candidates at all. If upper endpoints are omitted, two policies with the same first rule covering [0, 9) and distinct fallback values first differ at 9. Both cases appear in [the regression suite](../tests/Regression.lean).

[Audit.lean](../tests/Audit.lean) reports dependencies for seven results. The check rejects sorryAx. Standard Lean axioms such as propositional extensionality, choice and quotient soundness are allowed.
