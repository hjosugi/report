import Std

namespace LeanGuide.Language

structure Packet where
  accepted : Nat
  rejected : Nat

class RowCount (α : Type) where
  rows : α → Nat

instance : RowCount Packet where
  rows p := p.accepted + p.rejected

def rowsOf {α : Type} [RowCount α] (x : α) : Nat := RowCount.rows x

#guard rowsOf (Packet.mk 2 1) == 3

theorem swapAnd {P Q : Prop} (h : P ∧ Q) : Q ∧ P := ⟨h.2, h.1⟩

theorem swapAndSteps {P Q : Prop} (h : P ∧ Q) : Q ∧ P := by
  constructor
  · exact h.2
  · exact h.1

theorem transportCount {a b : Nat} (h : a = b) : a + 1 = b + 1 := by
  rw [h]

macro "doubleNat!" "(" t:term ")" : term => `(let value : Nat := $t; value + value)

example (value : Nat) : doubleNat!(value + 1) = (value + 1) + (value + 1) := rfl
#eval doubleNat!(rowsOf (Packet.mk 2 1))

end LeanGuide.Language
