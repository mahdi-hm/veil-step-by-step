module

public import Veil

-- Chapter 5: an unsat trace that is wrong on purpose.
set_option veil.violationIsError false

veil module LockTraceDemo

type client

individual free : Bool
relation holds : client → Bool

#gen_state

after_init {
  free := true
  holds C := false
}

action acquire (c : client) {
  require free
  free := false
  holds c := true
}

action release (c : client) {
  require holds c
  holds c := false
  free := true
}

safety [mutex] holds A ∧ holds B → A = B

#gen_spec

-- Wrong on purpose: claims no run of exactly 3 steps
-- ends with a holder.
unsat trace [no_holder_after_3] {
  any 3 actions
  assert (∃ a, holds a)
}

end LockTraceDemo
