module

public import Veil

-- Chapter 7: a `transition`, a step written as a formula
-- over the state before and after (primed names).
-- The model checker must list every post-state, so keep
-- all state finite: no `Nat` fields.

veil module TransitionDemo

type node

individual flag : Bool
relation r : node → Bool

#gen_state

after_init {
  flag := false
  r N := false
}

action mark (n : node) {
  r n := true
}

-- Fields not written with a prime stay the same.
transition toggle {
  flag' = !flag
}

safety [trivial] flag = true ∨ flag = false

#gen_spec

#model_check { node := Fin 2 } {}

end TransitionDemo
