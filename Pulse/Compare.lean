import Pulse.Cover
import Pulse.Stability

namespace Pulse

def Equiv (p q : Policy) : Prop := ∀ x, p.readAt x = q.readAt x

theorem representative (p q : Policy) (x : Nat) :
    ∃ y ∈ probes p q, y ≤ x ∧ p.readAt y = p.readAt x ∧ q.readAt y = q.readAt x := by
  obtain ⟨y, hm, le, h⟩ := cover (cuts p.rules ++ cuts q.rules) x
  exact ⟨y, hm, le,
    stable _ _ _ _ (h.restrict (fun c hc => List.mem_append_left _ hc)),
    stable _ _ _ _ (h.restrict (fun c hc => List.mem_append_right _ hc))⟩

theorem finite_iff (p q : Policy) :
    (∀ y ∈ probes p q, p.readAt y = q.readAt y) ↔ Equiv p q := by
  constructor
  · intro h x
    obtain ⟨y, hy, _, hp, hq⟩ := representative p q x
    exact hp.symm.trans ((h y hy).trans hq)
  · exact fun h y _ => h y

end Pulse

namespace Pulse

def equivalent (p q : Policy) : Bool :=
  (probes p q).all fun y => decide (p.readAt y = q.readAt y)

@[simp] theorem equivalent_iff (p q : Policy) :
    equivalent p q = true ↔ Equiv p q := by
  simpa [equivalent, List.all_eq_true] using finite_iff p q

instance (p q : Policy) : Decidable (Equiv p q) :=
  decidable_of_iff _ (equivalent_iff p q)

end Pulse
