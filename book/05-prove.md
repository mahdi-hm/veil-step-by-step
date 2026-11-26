# Proving a rule for every size

The model checker said the lock is safe for 3 clients. Now we prove it for any number of clients and any number of steps.

## Inductive invariants

You cannot walk every state of an unbounded system. So a proof uses induction instead. An invariant `I` is **inductive** when two things hold:

1. **Start.** `I` is true in every initial state.
2. **Step.** For every action: if `I` is true before the action, it is true after.

Then `I` is true in every reachable state. The proof never looks at paths, only at one step.

`#check_invariants` tries to prove that the conjunction of all your `safety` and `invariant` clauses is inductive.

## First try: `mutex` alone

`LockProofWeak.lean` is the correct lock, with only the `mutex` rule, and this command at the end:

```{.lean include="../lean/VeilBook/LockProofWeak.lean" from="#check_invariants" to="#check_invariants"}
```

```{.text include="../lean/outputs/LockProofWeak.out" lines="1-27"}
```

The start is fine. `release` keeps `mutex`. But `acquire` does not.

`doesNotThrow` is a check for each action, not a rule. It asks whether the action can fail an `assert`. These models have no `assert`, so it always passes.

## Read the counterexample

The failure is a **counterexample to induction** (CTI). It is a pre-state where the invariant holds, plus one action that breaks it.

Look at the TR one. Before: `free = true` and client 0 holds the lock. That state satisfies `mutex`, since only one client holds it. Then `acquire(c=1)` runs, because the lock looks free. After: both hold it.

Can that pre-state really happen? No. In the real lock, `free` is false while someone holds it. But `mutex` alone does not say so. The prover only knows what the invariant tells it.

![A CTI pre-state is allowed by the invariant but not reachable.](../images/diagrams/cti.png){width=78%}

Veil prints two forms of each counterexample:

- **WP** comes from the weakest-precondition goal. It shows a pre-state and an action, with no post-state.
- **TR** comes from the transition-relation goal. It also shows the post-state.

They may pick different values. Both show the same gap.

::: key
A CTI is not a bug path. It is a state that your invariant fails to rule out. Your job is to decide: is this pre-state reachable? If yes, it is a real bug. If no, add a helper invariant that excludes it.
:::

## Strengthen the invariant

Write down the fact the prover is missing:

```{.lean include="../lean/VeilBook/LockProof.lean" from="safety [mutex]" to="invariant"}
```

Run `#check_invariants` again (from `LockProof.lean`):

```{.text include="../lean/outputs/LockProof.out" lines="14-26"}
```

Every goal passes. `mutex` now holds for any number of clients, after any number of steps.

Why it works: before `acquire`, the guard says `free = true`. By `held_not_free`, nobody holds the lock. So after `acquire`, exactly one client holds it.

## How the SMT solver is used

For each pair of (action, clause), Veil builds one goal in first-order logic. It sends each goal to cvc5 or Z3. "Proved" means the solver found that the negated goal has no model. A CTI is the model the solver found when it does have one.

By default Veil trusts the solver's answer. You see this warning:

```{.text include="../lean/outputs/LockProofWeak.out" from="warning" to="warning"}
```

`LockProof.lean` sets this at the top of the file, before `veil module`:

```{.lean include="../lean/VeilBook/LockProof.lean" from="-- Rebuild" to="set_option"}
```

Now Veil turns each solver answer into a Lean proof, and the Lean kernel checks it. It is slower, but no part of the result rests on trusting the solver.

## When a proof fails

Use this loop.

1. **Run `#model_check` first.** If it finds a trace, you have a real bug. Fix the model before you try to prove anything.
2. **Read the CTI pre-state.** Find the fact that makes it impossible. Write that fact as an `invariant`.
3. **Check the new invariant with `#model_check`.** If the model checker breaks it, your helper is wrong: it excludes a reachable state. Chapter 6 shows this.
4. **Repeat** until every goal passes.

::: tip
Keep `#model_check` in the file while you add helpers. It catches a wrong helper in seconds. A wrong helper can never be proved, so it would waste your time.
:::

If the solver says "unknown" or times out, the goal may be outside what the solver decides well. Common causes are many nested quantifiers and heavy arithmetic. Keep the state simple: enums, `Bool` relations, and small comparisons on `Nat`.

In the editor, Veil's InfoView widget can insert a failing goal as a Lean `theorem` tagged `@[veil]`. You prove it with tactics, and `#check_invariants` then uses your proof. To check one action alone, use `#check_action <name>`.
