import Pulse.Witness

namespace Pulse

def eraseRule (p : Policy) (i : Nat) : Policy :=
  { p with rules := p.rules.eraseIdx i }

/-- Zero-based indices. Each deletion is considered in isolation. -/
def redundant (p : Policy) : List Nat :=
  (List.range p.rules.length).filter fun i => equivalent p (eraseRule p i)

theorem redundant_iff (p : Policy) (i : Nat) :
    i ∈ redundant p ↔ i < p.rules.length ∧ Equiv p (eraseRule p i) := by
  simp [redundant]

end Pulse
