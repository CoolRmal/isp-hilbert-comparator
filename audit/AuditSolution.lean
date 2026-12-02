import Minimal.Main

/-! Connect the pinned construction to the two independent paper targets. -/

namespace PaperAudit

open IspMinimal

local notation "H" => (lp (fun _ : ℕ => ℂ) 2 : Type)

theorem theorem_1_1 :
    ∃ A : H →L[ℂ] H, ∀ V : Submodule ℂ H,
      IsClosed (V : Set H) → Set.MapsTo A (V : Set H) (V : Set H) → V = ⊥ ∨ V = ⊤ := by
  obtain ⟨A, hA⟩ := IspMinimal.exists_no_invariant_subspace
  exact ⟨A, fun V hV hAV => hA V hV (fun _ hx => hAV hx)⟩

theorem exists_contraction :
    ∃ A : H →L[ℂ] H, ‖A‖ ≤ 1 ∧ ∀ V : Submodule ℂ H,
      IsClosed (V : Set H) → Set.MapsTo A (V : Set H) (V : Set H) → V = ⊥ ∨ V = ⊤ := by
  obtain ⟨J, hJ⟩ := exists_embed tower.K tower.V tower.rank_lt
  obtain ⟨A, hA⟩ := tower.exists_limit J hJ
  refine ⟨A, hA.norm_le, ?_⟩
  intro V hV hAV
  exact tower.no_invariant_subspace J hJ A hA V hV (fun _ hx => hAV hx)

end PaperAudit
