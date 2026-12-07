import MiniCLI.Basic

namespace MiniCLI

theorem parseRelPath_sound (raw : String) (segs : List String)
    (h : parseRelPath raw = some segs) :
    ∀ s ∈ segs, validSegment s = true := by
  unfold parseRelPath at h
  dsimp only at h
  cases h_all : (raw.splitOn "/").all validSegment
  · rw [h_all] at h
    contradiction
  · rw [h_all] at h
    injection h with h_eq
    subst h_eq
    intro s hs
    exact List.all_eq_true.mp h_all s hs

theorem rot90_order4 (x y : Nat) (hx : x ≤ 100) (hy : y ≤ 100) :
    rot90Step (rot90Step (rot90Step (rot90Step (x, y)))) = (x, y) := by
  simp only [rot90Step]
  have h1 : 100 - (100 - x) = x := by omega
  have h2 : 100 - (100 - y) = y := by omega
  rw [h1, h2]

theorem rot90_port_closure (p : Nat × Nat)
    (hp : p = (50, 0) ∨ p = (100, 50) ∨ p = (50, 100) ∨ p = (0, 50)) :
    let q := rot90Step p
    q = (50, 0) ∨ q = (100, 50) ∨ q = (50, 100) ∨ q = (0, 50) := by
  rcases hp with rfl | rfl | rfl | rfl <;> simp [rot90Step]

theorem quotePosix_nonempty (s : String) :
    (quotePosix s).length ≥ 2 := by
  unfold quotePosix
  rw [String.length_append, String.length_append]
  have h1 : "'".length = 1 := rfl
  rw [h1]
  omega

theorem quotePwsh_nonempty (s : String) :
    (quotePwsh s).length ≥ 2 := by
  unfold quotePwsh
  rw [String.length_append, String.length_append]
  have h1 : "'".length = 1 := rfl
  rw [h1]
  omega

end MiniCLI
