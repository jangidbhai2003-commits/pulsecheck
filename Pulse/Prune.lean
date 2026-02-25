import Pulse.Redundancy

namespace Pulse

/-- Work backwards so deleting a rule does not shift earlier indices.
Recheck against the current policy because redundant rules may interact. -/
def sweep (p : Policy) : Nat → Policy
  | 0 => p
  | i + 1 =>
    let q := eraseRule p i
    sweep (if equivalent p q then q else p) i

def prune (p : Policy) := sweep p p.rules.length

theorem sweep_safe (n : Nat) (p : Policy) : Equiv p (sweep p n) := by
  induction n generalizing p with
  | zero => exact fun _ => rfl
  | succ i ih =>
    intro x
    simp only [sweep]
    split
    · next h => exact ((equivalent_iff _ _).mp h x).trans (ih _ x)
    · exact ih p x

theorem prune_safe (p : Policy) : Equiv p (prune p) :=
  sweep_safe _ _

theorem sweep_size (n : Nat) (p : Policy) :
    (sweep p n).rules.length ≤ p.rules.length := by
  induction n generalizing p with
  | zero => exact Nat.le_refl _
  | succ i ih =>
    simp only [sweep]
    split
    · apply Nat.le_trans (ih _)
      simp [eraseRule, List.length_eraseIdx]
      <;> split <;> omega
    · exact ih p

theorem prune_size (p : Policy) : (prune p).rules.length ≤ p.rules.length :=
  sweep_size _ _

end Pulse
