import Std

namespace Pulse

inductive Level where
  | normal | warn | alarm
  deriving Repr, DecidableEq, Inhabited

def Level.label : Level → String
  | .normal => "normal"
  | .warn => "warn"
  | .alarm => "alarm"

structure Rule where
  lo : Nat
  hi : Nat
  level : Level
  deriving Repr, DecidableEq, Inhabited

/-- Half-open bands let adjacent rules share an endpoint. -/
def Rule.hit (r : Rule) (x : Nat) : Bool := decide (r.lo ≤ x ∧ x < r.hi)

structure Policy where
  rules : List Rule
  fallback : Level
  deriving Repr, Inhabited

end Pulse
