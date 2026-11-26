# From a design doc to a model

This chapter is the reason for the book. You have a design doc and no code yet. You want to know if the design is safe before anyone builds it.

## The design doc

Here is a short, made-up doc for a writer failover. It is the kind of doc a storage team writes.

::: {.note title="Design doc: writer failover (excerpt)"}
A cluster has one writer at a time. The control plane picks the writer and gives it an **epoch**, a number that grows by one at each failover.

When the writer looks unhealthy, the control plane promotes another node. The old writer may not know yet, and may keep sending writes for a while.

**Requirement:** storage must never accept a write from an old writer.

**Proposed fix:** each write carries the writer's epoch. Storage remembers the highest epoch it has seen and rejects writes from older epochs.
:::

## Map the doc to Veil

![Where each part of a design doc goes in a Veil model.](../images/diagrams/docmap.png){width=88%}

Read the doc and sort each sentence into one of these boxes.

| In the doc | In this model |
|---|---|
| "nodes", "control plane", "storage" | `type node`, plus fields for the control plane and storage |
| "an epoch that grows" | `individual current : Nat`, `function epochOf` |
| "the old writer may not know yet" | `relation believes`, separate from `current` |
| "promotes", "sends writes", "learns" | actions `promote`, `write`, `stepDown` |
| "must never accept a write from an old writer" | ghost flag `stale_write` and `safety` |
| "Proposed fix" | `immutable individual plan`, so one model holds several designs |

::: key
Give each component its **own** view of the world. Here the control plane knows `current`, but a node only knows its own `epochOf` and `believes`. Bugs live in the gap between what one part knows and what is true.
:::

## The model

```{.lean include="../lean/VeilBook/Failover.lean" lines="12-37"}
```

`plan` is `immutable`: part of the theory, fixed for one run. Each `#model_check` picks a value for it. So one file compares three designs.

`stale_write` is a ghost flag. Nothing in the real system stores it. It records that a bad thing happened, so a one-state rule can see it.

```{.lean include="../lean/VeilBook/Failover.lean" lines="39-68"}
```

`require current < 2` bounds the model to two failovers. Without it, `current` grows forever and the model checker never ends.

`write` has one branch per design. With `noFence`, storage accepts everything. With the fence, storage drops a write from an older epoch: the action changes nothing.

The rule, and three checks, one per design:

```{.lean include="../lean/VeilBook/Failover.lean" lines="70-78"}
```

## What the checker says

```{.text include="../lean/outputs/Failover.out" lines="28-55"}
```

The first check (`noFence`) fails too, as expected. Its trace is in `lean/outputs/Failover.out`.

The second check is the interesting one. **The proposed fix does not work.** Read the trace:

| Step | Action | What happened |
|---|---|---|
| 1 | `promote(n=1)` | Node 1 is writer, epoch 1 |
| 2 | `promote(n=0)` | Node 0 is writer, epoch 2. Node 1 still believes it is writer. |
| 3 | `write(n=1)` | Storage has seen no epoch above 1 yet (`storageEpoch = 0`). It accepts the old writer's write. |

The fence only helps after the new writer has written once. In the window before that, storage cannot know that epoch 1 is old.

The chart shows the same path, drawn from all 31 states of the model. Dashed red outlines mark the path; the bad state is marked ✗.

![Writer failover with fence-on-write. The dashed path ends in a stale write. "promote" is the control plane promoting a node.](../images/charts/failover-fence-on-write.png){height=6.3in}

## Fix the design

The third design, `fenceOnPromote`, tells storage the new epoch **as part of the promotion**. Storage is fenced before the new writer takes over. Its check passes: 9 states, no violation.

![Writer failover with fence-on-promote. No bad state is reachable.](../images/charts/failover-fence-on-promote.png){height=5in}

In a real system, "part of the promotion" must mean something concrete. For example, the control plane might not report the promotion as done until a storage quorum has stored the new epoch. The model tells you **what** must be true. The design must say **how**.

## Prove the fixed design

`FailoverProof.lean` is the same model with three changes:

1. An assumption that picks the design: `assumption [picked] plan = fenceOnPromote`.
2. No `require current < 2`. A proof does not need a bound.
3. Two helper invariants.

```{.lean include="../lean/VeilBook/FailoverProof.lean" lines="71-76"}
```

```{.text include="../lean/outputs/FailoverProof.out"}
```

Every goal passes, with `veil.smt.trust false`, so the Lean kernel checked each step. The rule holds for any number of nodes and any number of failovers.

## A checklist for your first work model

1. **Pick one component and one rule.** A replication handshake and "a replica never serves data from before its start point" is a good size. Do not model the whole service.
2. **Write the rules first**, in the words of the design reviewers. Each one becomes a `safety` clause. Never weaken a rule to make it pass.
3. **List the actors and what each one knows.** Each piece of local knowledge is a field.
4. **List every step, including the bad ones**: timeouts, crashes, retries, duplicate and late messages, and an old leader that has not heard the news.
5. **Keep it small**: `Fin 2` or `Fin 3` nodes, enums for phases, and bounded counters.
6. **Add `sat trace`s** for the happy paths, so you know the model can do real work.
7. **Model check each design option** with an `immutable` choice, as in this chapter.
8. **Draw the chart** with the `veil-statechart` skill, and review it with the design's author. The chart is easier to discuss than Lean code.
9. **Prove the chosen design** with `#check_invariants`. Write each helper invariant into the design doc as a stated assumption.
10. **Later, test the code against the model.** Replay each bug path as a test, one step per action. If the bug does not show, assume the model is wrong until you show otherwise.

::: warning
A model is only as good as its steps. If the real system can do something the model cannot, such as a node restarting with old memory, the proof says nothing about it. Every step you leave out is a stated assumption. Write them down.
:::

## Where to go next

- `Examples/Tutorial/Ring.lean` in the Veil workspace: leader election on a ring, with every line explained.
- `Examples/TLA/` and `Examples/Ivy/`: Paxos, Raft, two-phase commit, and more, translated from TLA+ and Ivy.
- `docs/DSL-Reference.md` and `docs/ModelChecker-Guide.md`: the full language and checker options.
- [veil.dev](https://veil.dev/) and the [CAV 2025 paper](https://link.springer.com/chapter/10.1007/978-3-031-98682-6_2).
