import Lean.Data.Json
import Pulse.Model

namespace Pulse
open Lean

structure RawRule where
  lo : Nat
  hi : Nat
  level : String
  deriving FromJson

structure Config where
  rules : List RawRule
  fallback : String
  deriving FromJson

def parseLevel : String → Except String Level
  | "normal" => .ok .normal
  | "warn" => .ok .warn
  | "alarm" => .ok .alarm
  | s => .error s!"unknown alert level '{s}'"

def decode (text : String) : Except String Policy := do
  let cfg : Config ← fromJson? (← Json.parse text)
  let d ← parseLevel cfg.fallback
  let rules ← cfg.rules.zipIdx.mapM fun (r, i) => do
    if r.lo ≥ r.hi then throw s!"rule {i+1}: expected lo < hi"
    return Rule.mk r.lo r.hi (← parseLevel r.level)
  return ⟨rules, d⟩

end Pulse
