# Simulated 0–1000 sensor index

These are synthetic readings for a mock dashboard. The fallback also applies outside the simulated range.
The alarm takes priority over the broader warning band. Moving its lower bound by one changes only 850.
The duplicate fixture repeats the highest priority rule. Either copy can go, but losing both changes the alert.

After building, run `.lake/build/bin/pulsecheck diff examples/baseline.json examples/changed.json`.
The expected exit code is 1 because the policies differ.
