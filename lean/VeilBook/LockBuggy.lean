module

public import Veil

-- Chapter 4: the same lock with one line missing.
-- Report violations as messages, so the file builds.
set_option veil.violationIsError false

veil module LockBuggy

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

-- BUG: no `require holds c`, so any client can release.
action release (c : client) {
  holds c := false
  free := true
}

safety [mutex] holds A ∧ holds B → A = B

#gen_spec

#model_check { client := Fin 3 } { }

end LockBuggy
