# Rules, and finding a bug

## `safety` and `invariant`

Veil has two words for a rule. They are checked the same way.

- `safety [name] P` is a rule you care about. It is the reason you wrote the model.
- `invariant [name] P` is a helper. You add it so a proof goes through (Chapter 5).

Both must hold in every reachable state. The model checker checks both. A rule is about **one** state. It cannot talk about the next state or the past.

::: tip
To state a rule about history, such as "storage never accepted a write from an old writer", add a ghost flag to the state. Set it in the action where the bad thing happens, and write the rule as `flag = false`. Chapter 8 does this.
:::

## Break the lock on purpose

Here is the lock with one line removed. `release` no longer checks that the caller holds the lock.

```{.lean include="../lean/VeilBook/LockBuggy.lean" from="-- BUG" to="}"}
```

The top of the file also sets one option:

```{.lean include="../lean/VeilBook/LockBuggy.lean" from="-- Report" to="set_option"}
```

By default a violation is a Lean **error**, so the file fails to build. With this option it is an info message. That is handy while you explore. Leave it off when the model is part of a build that must fail on a bug.

Run it:

```{.text include="../lean/outputs/LockBuggy.out"}
```

## Read the trace

The checker stops at the first violation. It prints a path from the start state to the bad state. Each state says which action led to it.

| Step | Action | What happened |
|---|---|---|
| 0 | init | Lock free |
| 1 | `acquire(c=1)` | Client 1 holds the lock |
| 2 | `release(c=0)` | Client 0, who does not hold it, frees it |
| 3 | `acquire(c=2)` | Client 2 takes the "free" lock. Now 1 and 2 both hold it. |

Relations print as lists. `holds = [1, 2]` means `holds` is true for clients 1 and 2.

The search goes breadth first, so this is a **shortest** path to a bad state. Short paths are easy to read.

Here is the chart. A dashed red outline marks each state on the shortest path to the bug. The bad state is marked ✗.

![The buggy lock. Two clients hold the lock after a non-holder releases.](../images/charts/lock-buggy.png){height=6.3in}

## Fix it

Put the guard back:

```{.lean include="../lean/VeilBook/Lock.lean" from="action release" to="}"}
```

This is `Lock.lean` from Chapter 3, which reports no violation.

::: key
A model-checker trace is a real path through **your model**. Before you call it a bug in the design, check that each step could really happen. If a step cannot happen, the model is wrong, not the design.
:::

## Is the model doing anything?

A model where no action can ever run breaks no rule. That is a silent failure. Guard against it with a `sat trace`: ask the solver to find a run.

```{.lean include="../lean/VeilBook/LockProof.lean" from="-- Not vacuous" to="}"}
```

Name actions without arguments. The solver picks the arguments. Put the `assert` in parentheses.

```{.text include="../lean/outputs/LockProof.out" lines="1-12"}
```

The solver also picked the size. One client is enough.

## Bounded checks for any size

`unsat trace` says "no run of this shape exists". It checks **every** size of `client` at once, but only for a fixed number of steps.

```{.lean include="../lean/VeilBook/LockProof.lean" from="-- Bounded check" to="}"}
```

A passing `unsat trace` prints nothing.

::: warning
`any 3 actions` means **exactly** 3 steps, and `assert` checks only the last state. To cover runs of 1, 2, and 3 steps, write three queries. Also, cost grows fast with length. Keep traces to about 6 steps.
:::

Here is an `unsat trace` that is wrong, to show a failure:

```{.lean include="../lean/VeilBook/LockTraceDemo.lean" from="-- Wrong on purpose" to="}"}
```

```{.text include="../lean/outputs/LockTraceDemo.out"}
```

## Which tool when

| Question | Tool |
|---|---|
| Can this bad state happen with 2 or 3 nodes? | `#model_check` |
| Can the system do the good thing at all? | `sat trace` |
| Is a bad state reachable in N steps, for any size? | `unsat trace` |
| Is the rule true for all sizes and all runs? | `#check_invariants` |
