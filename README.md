# PulseCheck

**Find the first sensor reading whose alert changes after a configuration edit.** PulseCheck compares ordered JSON rule lists over all natural numbers. The comparison, smallest counterexample and rule removal guarantees are proved in Lean 4.

A dashboard update moves the alarm threshold from 850 to 851. A smoke test at 800 and 900 passes in both versions. At exactly 850 the new dashboard shows a warning instead of an alarm.

| Sensor index | Before | After |
|---:|---|---|
| 849 | warn | warn |
| **850** | **alarm** | **warn** |
| 851 | alarm | alarm |

## Try the example

Install [Elan](https://lean-lang.org/install/manual/) and run these commands in the project root. The toolchain file pins Lean 4.19.0. There are no external Lean packages.

```sh
lake build
bin=.lake/build/bin/pulsecheck
"$bin" diff examples/baseline.json examples/changed.json
# first difference at 850: alarm -> warn
```

The difference returns exit code 1 by design. To try redundancy analysis in the same terminal, run

```sh
"$bin" eval examples/baseline.json 850
"$bin" lint examples/duplicate.json
"$bin" prune examples/duplicate.json > clean.json
"$bin" diff examples/baseline.json clean.json
```

The lint result is `[1, 2]`. Each of the first two rules can be removed individually. Removing both would lose the alarm. The pruner keeps one copy and the last command prints `equivalent`. Write to a fresh output path because shell redirection truncates its target.

## Input contract

```json
{
  "fallback": "normal",
  "rules": [
    {"lo": 850, "hi": 1001, "level": "alarm"},
    {"lo": 700, "hi": 1001, "level": "warn"}
  ]
}
```

Each rule covers `lo ≤ x < hi` with natural-number endpoints and `lo < hi`. The first matching rule wins. Labels are case-sensitive. A missing match uses the fallback, including after the final band. For example, 1001 returns normal here. These synthetic rules are for a simulated dashboard.

| Command | Result |
|---|---|
| `eval FILE N` | Label at one reading |
| `diff OLD NEW` | Equivalent or the first mismatch and both labels |
| `lint FILE` | One-based indices of individually removable rules |
| `prune FILE` | Simplified JSON on standard output |

Successful operations return 0. A detected difference returns 1. Input and usage errors return 2 and print to standard error.

## Verification

Run `bash verify.sh` to build, check concrete Lean examples, test CLI behavior, compare 7,396 ordered policy pairs against an independent evaluator and inspect proof dependencies. See [proof guide](docs/Proofs.md) and [limits](docs/Limits.md).

The CLI reads files and reports changes. It does not connect to devices or modify the supplied rules. The proofs concern the decoded mathematical model. The JSON codec and executable are tested separately.
