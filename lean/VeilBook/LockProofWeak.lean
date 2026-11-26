module

public import Veil

-- Chapter 5: try to prove `mutex` with no helper invariant.
set_option veil.violationIsError false

veil module LockProofWeak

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

#check_invariants

end LockProofWeak
