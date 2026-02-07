import Pulse.Cuts

namespace Pulse

/-- A representative at or below x exists even beyond the last cut.
Zero supplies the witness below the first cut and for empty policies. -/
theorem cover (cs : List Nat) (x : Nat) :
    ∃ y ∈ 0 :: cs, y ≤ x ∧ SameCell cs y x := by
  induction cs with
  | nil => exact ⟨0, by simp, Nat.zero_le _, by simp [SameCell]⟩
  | cons c cs ih =>
    obtain ⟨y, hy, hle, cell⟩ := ih
    by_cases hc : y < c ∧ c ≤ x
    · refine ⟨c, by simp, hc.2, ?_⟩
      intro d hd
      rcases List.mem_cons.mp hd with rfl | hd
      · omega
      · have := cell d hd
        omega
    · refine ⟨y, by simp at hy ⊢; exact hy.imp_right Or.inr, hle, ?_⟩
      intro d hd
      rcases List.mem_cons.mp hd with rfl | hd
      · omega
      · exact cell d hd

end Pulse
