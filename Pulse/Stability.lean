import Pulse.Cuts

namespace Pulse

theorem hit_stable (r : Rule) (x y : Nat)
    (lo : r.lo ≤ x ↔ r.lo ≤ y) (hi : r.hi ≤ x ↔ r.hi ≤ y) :
    r.hit x = r.hit y := by
  have lt : x < r.hi ↔ y < r.hi := by omega
  simp [Rule.hit, lo, lt]

theorem stable (d : Level) (rs : List Rule) (x y : Nat)
    (h : SameCell (cuts rs) x y) : eval d x rs = eval d y rs := by
  induction rs with
  | nil => rfl
  | cons r rs ih =>
    have e := hit_stable r x y (h r.lo (by simp [cuts])) (h r.hi (by simp [cuts]))
    have tail := ih (h.restrict (fun c hc => by simp [cuts, hc]))
    simp only [eval, e, tail]

end Pulse
