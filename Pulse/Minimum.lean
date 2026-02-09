import Std

namespace Pulse

/-- No sentinel value is safe on an unbounded domain. -/
def least : List Nat → Option Nat
  | [] => none
  | x :: xs => some (min x ((least xs).getD x))

theorem least_none (xs : List Nat) : least xs = none ↔ xs = [] := by
  cases xs <;> simp [least]

theorem least_spec (xs : List Nat) (m : Nat) (h : least xs = some m) :
    m ∈ xs ∧ ∀ x ∈ xs, m ≤ x := by
  induction xs generalizing m with
  | nil => contradiction
  | cons a xs ih =>
    cases he : least xs with
    | none =>
      have := (least_none xs).mp he
      subst xs
      simp [least] at h
      subst m
      simp
    | some b =>
      obtain ⟨hb, lower⟩ := ih b he
      simp [least, he] at h
      subst m
      constructor
      · by_cases hab : a ≤ b
        · simp [Nat.min_eq_left hab]
        · simp [Nat.min_eq_right (Nat.le_of_not_le hab), hb]
      · intro x hx
        rcases List.mem_cons.mp hx with rfl | hx
        · exact Nat.min_le_left _ _
        · exact Nat.le_trans (Nat.min_le_right _ _) (lower x hx)

end Pulse
