import Std

namespace LeanGuide

def totalRows : List Nat → Nat
  | [] => 0
  | rows :: rest => rows + totalRows rest

theorem totalRows_append (xs ys : List Nat) :
    totalRows (xs ++ ys) = totalRows xs + totalRows ys := by
  induction xs with
  | nil => simp [totalRows]
  | cons rows rest ih => simp [totalRows, ih, Nat.add_assoc]

def readAt {α : Type} (xs : Array α) (i : Fin xs.size) : α :=
  xs[i.val]'i.isLt

def readAt? {α : Type} (xs : Array α) (i : Nat) : Option α :=
  xs[i]?

#guard totalRows [] == 0
#guard totalRows ([12, 0] ++ [7]) == 19
#guard readAt #[10, 20, 30] ⟨1, by decide⟩ == 20
#guard readAt? #[10, 20, 30] 3 == none
#guard readAt? (#[] : Array Nat) 0 == none

#eval totalRows [12, 0, 7]
#eval readAt? #[10, 20, 30] 3
#print axioms totalRows_append

end LeanGuide
