import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

namespace LeanGuide.Algebra

theorem diffSquares (a b : ℚ) : (a + b) * (a - b) = a ^ 2 - b ^ 2 := by
  ring

theorem usedWithinQuota (quota used spare : ℚ)
    (hBudget : used + spare ≤ quota) (hSpare : 0 ≤ spare) : used ≤ quota := by
  linarith

example : (7 + 2 : ℚ) * (7 - 2) = 45 := by norm_num
#eval ((7 + 2) * (7 - 2) : ℚ)
#print axioms diffSquares
#print axioms usedWithinQuota

end LeanGuide.Algebra
