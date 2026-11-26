module

public import Veil

-- Chapter 7: a skeleton that shows each part once.

veil module Skeleton

type node                        -- uninterpreted type
enum phase = {idle, busy}        -- fixed values
immutable individual cap : Nat   -- theory: fixed per run

individual p : phase             -- one value
relation r : node → Bool         -- a set of nodes
function f : node → Nat          -- a value per node

#gen_state

assumption [cap_pos] cap ≥ 1     -- only about immutables

after_init {
  p := idle
  r N := false                   -- capitals mean ∀
  f N := 0
}

action start (n : node) {
  require p = idle               -- guard
  p := busy
  r n := true
}

action finish (n : node) {
  require r n
  p := idle
  r n := false
  if f n < cap then              -- a bounded counter
    f n := f n + 1
}

safety [one_busy] r X ∧ r Y → X = Y
invariant [busy_if_r] r X → p = busy

#gen_spec

#model_check { node := Fin 3 } { cap := 2 }
#check_invariants

end Skeleton
