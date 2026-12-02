import Mathlib

/-! Independent statements of Theorem 1.1 and its accompanying norm bound. -/

namespace PaperAudit

local notation "H" => (lp (fun _ : ℕ => ℂ) 2 : Type)

/-- Theorem 1.1. One bounded operator on complex ℓ² has only trivial closed invariant subspaces. -/
theorem theorem_1_1 :
    ∃ A : H →L[ℂ] H, ∀ V : Submodule ℂ H,
      IsClosed (V : Set H) → Set.MapsTo A (V : Set H) (V : Set H) → V = ⊥ ∨ V = ⊤ := by
  sorry

/-- The same assertion with the norm bound stated directly after Theorem 1.1. -/
theorem exists_contraction :
    ∃ A : H →L[ℂ] H, ‖A‖ ≤ 1 ∧ ∀ V : Submodule ℂ H,
      IsClosed (V : Set H) → Set.MapsTo A (V : Set H) (V : Set H) → V = ⊥ ∨ V = ⊤ := by
  sorry

end PaperAudit
