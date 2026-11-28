import Std

namespace LeanGuide.Input

def parseCount (field : String) : Except String Nat := do
  let some count := field.toNat? | throw s!"invalid count: {field}"
  return count

def describe (fields : List String) : String :=
  match fields.mapM parseCount with
  | .ok counts => s!"rows={counts.sum}"
  | .error message => message

#guard describe [] == "rows=0"
#guard describe ["12", "0", "7"] == "rows=19"
#guard describe ["12", "-1", "bad"] == "invalid count: -1"

end LeanGuide.Input

def main : IO Unit := do
  IO.println (LeanGuide.Input.describe ["12", "0", "7"])
  IO.println (LeanGuide.Input.describe ["12", "-1", "bad"])
