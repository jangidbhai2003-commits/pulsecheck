import Pulse.Compare
import Pulse.Minimum

namespace Pulse

def differences (p q : Policy) :=
  (probes p q).filter fun x => decide (p.readAt x ≠ q.readAt x)

def firstDiff (p q : Policy) := least (differences p q)

theorem mem_diff (p q : Policy) (x : Nat) :
    x ∈ differences p q ↔ x ∈ probes p q ∧ p.readAt x ≠ q.readAt x := by
  simp [differences]

theorem diff_none (p q : Policy) : firstDiff p q = none ↔ Equiv p q := by
  rw [firstDiff, least_none, ← finite_iff]
  constructor
  · intro h y hy
    apply Classical.byContradiction
    intro hn
    have hm := (mem_diff p q y).mpr ⟨hy, hn⟩
    simp [h] at hm
  · intro h
    apply List.eq_nil_iff_forall_not_mem.mpr
    intro x hx
    obtain ⟨hp, hn⟩ := (mem_diff p q x).mp hx
    exact hn (h x hp)

theorem diff_minimal (p q : Policy) (m : Nat) (h : firstDiff p q = some m) :
    p.readAt m ≠ q.readAt m ∧ ∀ x, p.readAt x ≠ q.readAt x → m ≤ x := by
  obtain ⟨hm, lower⟩ := least_spec (differences p q) m h
  refine ⟨((mem_diff p q m).mp hm).2, ?_⟩
  intro x hx
  obtain ⟨y, hy, le, a, b⟩ := representative p q x
  exact Nat.le_trans (lower y ((mem_diff p q y).mpr ⟨hy, by rwa [a, b]⟩)) le

end Pulse
