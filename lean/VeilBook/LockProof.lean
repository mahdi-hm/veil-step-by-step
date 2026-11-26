module

public import Veil

-- Chapter 5: the lock, proved for any number of clients.
-- Rebuild SMT answers as proofs the kernel checks.
set_option veil.smt.trust false

veil module LockProof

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
-- Helper: while someone holds the lock, it is not free.
invariant [held_not_free] holds C → free = false

#gen_spec

-- Not vacuous: a client can get the lock and give it back.
sat trace [round_trip] {
  acquire
  release
  assert (free = true)
}

-- Bounded check, any number of clients: no run of
-- exactly 3 steps ends with two holders.
unsat trace [no_two_holders] {
  any 3 actions
  assert (∃ a b, a ≠ b ∧ holds a ∧ holds b)
}

#model_check { client := Fin 3 } { }

#check_invariants

end LockProof
