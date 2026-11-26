module

public import Veil

-- Chapter 6: two-phase commit, after Lamport's TLA+
-- "TwoPhase" spec. One transaction manager (TM),
-- many resource managers (RMs).
set_option veil.smt.trust false

veil module TwoPhase

type rm

enum rmState = {working, prepared, committed, aborted}
enum tmState = {init, tmCommitted, tmAborted}

-- What each RM and the TM believe.
function rs : rm → rmState
individual tm : tmState
-- The RMs the TM has heard "prepared" from.
relation tmPrepared : rm → Bool
-- Messages ever sent. None is lost or taken back.
relation msgPrepared : rm → Bool
individual msgCommit : Bool
individual msgAbort : Bool

#gen_state

after_init {
  rs R := working
  tm := init
  tmPrepared R := false
  msgPrepared R := false
  msgCommit := false
  msgAbort := false
}

-- RM side.
action rmPrepare (r : rm) {
  require rs r = working
  rs r := prepared
  msgPrepared r := true
}

action rmChooseToAbort (r : rm) {
  require rs r = working
  rs r := aborted
}

action rmRcvCommit (r : rm) {
  require msgCommit
  rs r := committed
}

action rmRcvAbort (r : rm) {
  require msgAbort
  rs r := aborted
}

-- TM side.
action tmRcvPrepared (r : rm) {
  require tm = init
  require msgPrepared r
  tmPrepared r := true
}

action tmCommit {
  require tm = init
  require ∀ r, tmPrepared r
  tm := tmCommitted
  msgCommit := true
}

action tmAbort {
  require tm = init
  tm := tmAborted
  msgAbort := true
}

-- The rule: no RM commits while another aborts.
safety [consistent]
  ¬ (rs R1 = committed ∧ rs R2 = aborted)

-- Helper invariants, found one CTI at a time.
invariant [committed_needs_msg]
  rs R = committed → msgCommit
invariant [commit_needs_all] msgCommit → tmPrepared R
invariant [tm_heard_rm] tmPrepared R → msgPrepared R
invariant [prepared_left_working]
  msgPrepared R → rs R ≠ working
invariant [commit_msg_iff_tm] msgCommit ↔ tm = tmCommitted
invariant [abort_msg_iff_tm] msgAbort ↔ tm = tmAborted
invariant [prepared_abort_needs_msg]
  msgPrepared R ∧ rs R = aborted → msgAbort

#gen_spec

-- Not vacuous: both outcomes can happen.
sat trace [can_commit] {
  rmPrepare
  tmRcvPrepared
  tmCommit
  rmRcvCommit
  assert (∃ r, rs r = committed)
}

sat trace [can_abort] {
  tmAbort
  rmRcvAbort
  assert (∃ r, rs r = aborted)
}

#model_check { rm := Fin 3 } { }

#check_invariants

end TwoPhase
