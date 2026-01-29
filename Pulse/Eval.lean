import Pulse.Model

namespace Pulse

def eval (d : Level) (x : Nat) : List Rule → Level
  | [] => d
  | r :: rs => if r.hit x then r.level else eval d x rs

def Policy.readAt (p : Policy) (x : Nat) := eval p.fallback x p.rules

theorem first_hit (d : Level) (x : Nat) (r : Rule) (rs : List Rule)
    (h : r.hit x = true) : eval d x (r :: rs) = r.level := by
  simp [eval, h]

theorem fallback_of_miss (d : Level) (x : Nat) (rs : List Rule)
    (h : ∀ r ∈ rs, r.hit x = false) : eval d x rs = d := by
  induction rs with
  | nil => rfl
  | cons r rs ih =>
    simp only [List.forall_mem_cons] at h
    simp [eval, h.1, ih h.2]

end Pulse
