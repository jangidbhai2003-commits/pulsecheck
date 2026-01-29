import Pulse.Eval

namespace Pulse

def cuts : List Rule → List Nat
  | [] => []
  | r :: rs => r.lo :: r.hi :: cuts rs

def probes (p q : Policy) : List Nat := 0 :: (cuts p.rules ++ cuts q.rules)

/-- Two readings lie on the same side of every cut. -/
def SameCell (cs : List Nat) (a b : Nat) : Prop :=
  ∀ c ∈ cs, c ≤ a ↔ c ≤ b

theorem SameCell.restrict {cs ds : List Nat} {a b : Nat}
    (h : SameCell cs a b) (sub : ∀ c ∈ ds, c ∈ cs) : SameCell ds a b :=
  fun c hc => h c (sub c hc)

end Pulse
