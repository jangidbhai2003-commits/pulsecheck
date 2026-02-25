import Pulse
open Pulse Lean

def loadPolicy (path : String) : IO Policy := do
  match decode (← IO.FS.readFile path) with
  | .ok p => return p
  | .error msg => throw (IO.userError s!"{path}: {msg}")

def renderPolicy (p : Policy) : Json :=
  let rs := p.rules.map fun r => Json.mkObj
    [("lo", toJson r.lo), ("hi", toJson r.hi), ("level", toJson r.level.label)]
  Json.mkObj [("fallback", toJson p.fallback.label), ("rules", toJson rs)]

def main (args : List String) : IO UInt32 := do
  try
    match args with
    | ["diff", a, b] =>
      let p ← loadPolicy a
      let q ← loadPolicy b
      match firstDiff p q with
      | none => IO.println "equivalent"
      | some x =>
        IO.println s!"first difference at {x}: {(p.readAt x).label} -> {(q.readAt x).label}"
        return (1 : UInt32)
    | ["lint", a] =>
      let ids := (redundant (← loadPolicy a)).map (· + 1)
      IO.println s!"individually removable rules (1-based): {ids}"
    | ["prune", a] =>
      IO.println (renderPolicy (prune (← loadPolicy a))).pretty
    | ["eval", a, value] =>
      let some x := value.toNat? | throw (IO.userError "expected a natural number")
      IO.println ((← loadPolicy a).readAt x).label
    | _ =>
      IO.eprintln "usage: pulsecheck diff A B | lint A | prune A | eval A N"
      return (2 : UInt32)
    return (0 : UInt32)
  catch e =>
    IO.eprintln (toString e)
    return (2 : UInt32)
