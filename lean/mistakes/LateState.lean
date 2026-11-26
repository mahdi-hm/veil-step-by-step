module

public import Veil

-- Chapter 3: a lock shared by a few clients.

veil module LateState

type client

individual free : Bool
relation holds : client → Bool

#gen_state

individual count : Nat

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

#model_check { client := Fin 3 } { }

end LateState
