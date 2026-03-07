import Pulse
open Pulse

-- All valid bands over endpoints 0,1,2 with two possible outputs.
def bands : List Rule :=
  [(0, 1), (0, 2), (1, 2)].flatMap fun (l, h) =>
    [Level.normal, Level.alarm].map fun label => ⟨l, h, label⟩

def policies : List Policy :=
  let lists := [[]] ++ bands.map (fun a => [a]) ++
    bands.flatMap (fun a => bands.map (fun b => [a, b]))
  [Level.normal, Level.alarm].flatMap fun d => lists.map fun rs => ⟨rs, d⟩

-- Independent interpreter: overwrite lower-priority decisions in reverse.
def reference (p : Policy) (x : Nat) : Level :=
  p.rules.reverse.foldl (fun acc r =>
    if x < r.lo || x ≥ r.hi then acc else r.level) p.fallback

def main : IO Unit := do
  unless policies.length == 86 do throw (IO.userError "wrong fixture count")
  for p in policies do
    let clean := prune p
    for x in [0, 1, 2] do
      unless reference p x == clean.readAt x do throw (IO.userError s!"pruning: {repr p}")
    for q in policies do
      let expected := [0, 1, 2].find? fun x => reference p x != reference q x
      unless firstDiff p q == expected && equivalent p q == expected.isNone do
        throw (IO.userError s!"comparison: {repr p}, {repr q}")
  IO.println s!"{policies.length ^ 2} ordered pairs passed"
