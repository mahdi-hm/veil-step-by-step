module

public import Veil

-- Chapter 3: a lock shared by a few clients.

veil module DocComment

type client

individual free : Bool
/-- Who holds the lock. -/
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

#model_check { client := Fin 3 } { }

end DocComment
