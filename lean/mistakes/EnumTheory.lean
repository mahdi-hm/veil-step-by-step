module

public import Veil

-- Chapter 8: writer failover, from a short design doc.
-- Three designs in one model. The theory picks one
-- design for each #model_check.
set_option veil.violationIsError false

veil module EnumTheory

type node

-- Which design we are checking.
enum design = {noFence, fenceOnWrite, fenceOnPromote}
immutable individual plan : design

-- Control plane: current writer epoch (0 = none yet).
individual current : Nat
-- Each node: the epoch it was promoted with, and
-- whether it thinks it is the writer.
function epochOf : node → Nat
relation believes : node → Bool
-- Storage: the highest epoch it has accepted a write from.
individual storageEpoch : Nat
-- Ghost flag: storage accepted a write from an old writer.
individual stale_write : Bool

#gen_state

after_init {
  current := 0
  epochOf N := 0
  believes N := false
  storageEpoch := 0
  stale_write := false
}

-- The control plane makes `n` the new writer.
-- At most two promotions keep the state space small.
action promote (n : node) {
  require current < 2
  current := current + 1
  epochOf n := current
  believes n := true
  if plan = fenceOnPromote then
    storageEpoch := current
}

-- `n` sends a write to storage.
action write (n : node) {
  require believes n
  if plan = noFence then
    if epochOf n ≠ current then
      stale_write := true
  else
    -- Storage rejects a write from an older epoch.
    if epochOf n ≥ storageEpoch then
      storageEpoch := epochOf n
      if epochOf n ≠ current then
        stale_write := true
}

-- An old writer learns it was replaced and steps down.
action stepDown (n : node) {
  require believes n ∧ epochOf n ≠ current
  believes n := false
}

-- Design doc rule: storage never accepts a write
-- from an old writer.
safety [no_stale_write] stale_write = false

#gen_spec

#model_check { node := Fin 2 } { plan := design.noFence }
#model_check { node := Fin 2 } { plan := .fenceOnWrite }
#model_check { node := Fin 2 } { plan := .fenceOnPromote }

end EnumTheory
