module

public import Veil

-- Chapter 7: every cheat-sheet form in one file, so each
-- one is known to build at this Veil commit.
set_option veil.violationIsError false

veil module CheatSheet

type node
instantiate tot : TotalOrder node
open TotalOrder

individual k : Nat
individual flag : Bool
relation r : node → Bool

#gen_state

ghost relation someR := ∃ n, r n

after_init {
  k := 0
  flag := false
  r N := false
}

procedure bump {
  if k < 2 then
    k := k + 1
}

action a (n : node) {
  require ¬ r n
  assume k < 3
  r n := true
  bump
}

action b {
  flag := *
}

action c {
  let x ← pick Bool
  flag := x
}

action d {
  let n :| r n
  r n := false
}

action e (n : node) {
  assert k ≤ 2
  r n := false
}

safety [k_small] k ≤ 2
termination [all_set] ∀ n, r n
state_constraint [bounded] k ≤ 2

#gen_spec

#gen_executable

#model_check { node := Fin 2 } {} (maxDepth := 12)
#model_check interpreted { node := Fin 2 } {}
#simulate { node := Fin 2 } {} (numTraces := 20) (maxSteps := 10) (seed := 42)

#check_action a

end CheatSheet
