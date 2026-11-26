# Common mistakes and a cheat sheet

## Mistakes, with the real errors

Each error below came from breaking `Lock.lean` (or `Failover.lean`) in one place, on purpose. These are the only snippets in the book that do not build. The broken files and their full logs are in `lean/mistakes/`. File paths and long lists are trimmed.

### A doc comment before a Veil declaration

```lean
/-- Who holds the lock. -/
relation holds : client → Bool
```

```text
error: unexpected token 'relation'; expected '#guard_msgs', 'abbrev', …
```

Use `--` or `/- ... -/` before Veil declarations, not `/-- ... -/`.

### State declared after `#gen_state`

```text
error: The state of module LateState has already been defined. It can no longer be changed!
```

Declare every `individual`, `relation`, and `function` before `#gen_state`. The same holds for `assumption`: put all state above it.

### A check before `#gen_spec`

```text
error: The specification of module NoGenSpec has not been finalized. Please call #gen_spec first!
```

This error often follows an earlier one. Fix the **first** error in the log, then build again.

### The wrong enum spelling in a theory

```lean
#model_check { node := Fin 2 } { plan := design.noFence }
```

```text
error(lean.unknownIdentifier): Unknown identifier `design.noFence`
```

Inside actions and rules, write the bare name: `plan = noFence`. Inside the braces of `#model_check`, write a leading dot: `plan := .noFence`.

### More traps (no error, just wrong answers)

::: {.warning title="Silent traps"}
- **Unbounded counters.** A `Nat` that can grow forever makes the state space infinite, and `#model_check` never ends. Bound it with a `require`, or saturate it: `if k < 2 then k := k + 1`.
- **A vacuous model.** If no action can run, every rule holds. Add a `sat trace` for each behavior you expect.
- **`any N actions` is exactly N.** And `assert` checks only the final state.
- **Model checking is a test.** It covers only the sizes you gave. Say "holds for 3 nodes", not "holds".
- **`Prop` relations.** Make relations `Bool`-valued, or the model checker cannot run the model.
- **`lake env lean`** may fail to find cvc5. Use `lake lean`.
- **`transition` with a `Nat` field.** The model checker must list every post-state, so it fails with "could not extract executable choices". Write the step as an `action`.
:::

## Cheat sheet

### File skeleton

This is `Skeleton.lean`. It builds, and both checks pass.

```{.lean include="../lean/VeilBook/Skeleton.lean"}
```

```{.text include="../lean/outputs/Skeleton.out" lines="1-1"}
```

### Statements inside an action

Every form in these tables builds. Each one is used in a book model, most in `CheatSheet.lean` and `TransitionDemo.lean`.


| Write | Meaning |
|---|---|
| `require P` | Guard: the action runs only if `P` |
| `assume P` | Drop runs where `P` is false |
| `assert P` | Must hold; a failure is a bug |
| `x := e` | Update a field |
| `r a := true` | Update a relation at one point |
| `r N := false` | Update a relation at every point |
| `x := *` | Any value (nondeterministic) |
| `let b ← pick Bool` | Pick any value of a type |
| `let x :| P` | Pick a value that satisfies `P` |
| `if P then ... else ...` | Branch |
| `procedure p { ... }` | Helper called by actions; define it before its callers |

### Commands

| Command | Does |
|---|---|
| `#gen_state` | Builds the state type |
| `#gen_spec` | Finishes the model; checks come after |
| `#model_check {types} {theory}` | Walks every state of one instance |
| `#model_check ... (maxDepth := 12)` | Same, but stops at depth 12 |
| `#model_check interpreted ...` | No native compile; good for small models |
| `#simulate {types} {theory} (numTraces := 2000) (maxSteps := 500)` | Random walks |
| `sat trace [n] { a b assert (P) }` | Find a run with these steps |
| `unsat trace [n] { any 4 actions assert (P) }` | No run of exactly 4 steps ends in `P` |
| `#check_invariants` | Inductive proof of all clauses |
| `#check_action name` | Same, for one action |
| `#gen_executable` | Build the runnable model without searching |

### Options (put them before `veil module`)

| Option | Effect |
|---|---|
| `set_option veil.violationIsError false` | A violation is info, not an error |
| `set_option veil.smt.trust false` | Kernel-check every SMT answer |

### Other declarations

| Write | Meaning |
|---|---|
| `termination P` | States with no next step must satisfy `P`, or it is a deadlock |
| `state_constraint P` | The model checker drops states where `P` is false |
| `ghost relation g (n : node) := ...` | A derived fact, for rules |
| `instantiate tot : TotalOrder node` | Add a standard structure, with its axioms |
| `transition t { flag' = !flag }` | A step as a formula; primed names are after. Slow to model check, and all state must be finite |

### Reading output

| You see | Meaning |
|---|---|
| `No violation (explored N states)` | No reachable state broke a rule, in this instance |
| `Violation: safety_failure (violates: p)` | A path to a state that breaks `p` follows |
| `Satisfying trace found` | A `sat trace` found a run |
| `Counterexample found` | An `unsat trace` found a run it said was impossible |
| `p ... ❌` with `Counterexample (WP/TR)` | A CTI: add a helper or find a bug |
| `Trusting SMT solver for N goals` | Proof relies on the solver; see `veil.smt.trust` |
