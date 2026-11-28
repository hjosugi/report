import Std

namespace LeanGuide.Optimizer

inductive Expr where
  | lit (value : Nat)
  | var (name : String)
  | add (left right : Expr)
  deriving Repr, DecidableEq

def eval (env : String → Nat) : Expr → Nat
  | .lit n => n
  | .var x => env x
  | .add l r => eval env l + eval env r

def foldAdd : Expr → Expr → Expr
  | .lit a, .lit b => .lit (a + b)
  | l, r => .add l r

def foldConstants : Expr → Expr
  | .lit n => .lit n
  | .var x => .var x
  | .add l r => foldAdd (foldConstants l) (foldConstants r)

theorem eval_foldAdd (env : String → Nat) (l r : Expr) :
    eval env (foldAdd l r) = eval env l + eval env r := by
  cases l <;> cases r <;> rfl

theorem eval_foldConstants (env : String → Nat) (e : Expr) :
    eval env (foldConstants e) = eval env e := by
  induction e with
  | lit n => rfl
  | var x => rfl
  | add l r ihL ihR => simp only [foldConstants, eval_foldAdd, eval, ihL, ihR]

def sample : Expr := .add (.var "x") (.add (.lit 2) (.lit 3))

example : foldConstants sample = .add (.var "x") (.lit 5) := rfl
example : eval (fun _ => 4) (foldConstants sample) = 9 := rfl
#eval eval (fun _ => 4) (foldConstants sample)
#print axioms eval_foldConstants

end LeanGuide.Optimizer
