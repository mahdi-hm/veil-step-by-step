# What Veil is

Veil is a Lean 4 library for one job. You describe a system that moves from state to state. Then you check that a rule holds in every state it can reach.

The system can be a lock, a protocol, a replication handshake, or a commit pipeline. The rule is a sentence like "at most one node is the writer".

Veil comes from the VERSE lab. The paper is [Veil: A Framework for Automated and Interactive Verification of Transition Systems](https://link.springer.com/chapter/10.1007/978-3-031-98682-6_2) (CAV 2025). The project site is [veil.dev](https://veil.dev/).

## Three tools in one file

A Veil file gives you three tools. All three read the same model.

| Tool | Command | What it tells you |
|---|---|---|
| Model checker | `#model_check` | Walks every state of a small instance. Finds a bug path if one exists there. |
| Trace query | `sat trace`, `unsat trace` | Asks the SMT solver about runs of a fixed length, for any size. |
| Prover | `#check_invariants` | Proves the rule for every size and every run length. |

The model checker is a test. It is fast and gives you a concrete bug path. It only covers the instance you pick, such as 3 nodes.

The prover is a proof. It covers all sizes. It needs more help from you, in the form of helper invariants (Chapter 5).

## The workflow

![The Veil workflow. Dashed arrows go back when a check fails.](../images/diagrams/workflow.png){width=92%}

1. Start from a design doc, or from what you know about the system.
2. Write the model: the state, the start state, and the actions.
3. Write the rules as `safety` clauses.
4. Run `#model_check` on a small instance. A trace means a bug in the design or in the model. Fix and repeat.
5. Run `#check_invariants`. A failure gives you a counterexample to induction. Add a helper invariant and repeat.

Steps 4 and 5 are loops. Most of your time goes there, and that is where you learn about the design.

## When to use Veil, and when plain Lean

Plain Lean can state anything. You write the state as a `structure`, the steps as a relation, and prove theorems with tactics. That is flexible, but every proof is work.

Veil gives you a small language for state machines and does most proofs for you. It turns each proof goal into first-order logic and sends it to an SMT solver (cvc5 or Z3).

::: key
Use Veil when the thing you care about is "this bad state can never happen" in a system of nodes, messages, and steps. Use plain Lean for math, for data structure proofs, or when the logic does not fit first-order logic.
:::

You can mix both. A Veil model is Lean code. When the solver cannot prove a goal, you can prove it by hand with Lean tactics (Chapter 5).

::: {.note title="Out of scope"}
Veil can also check liveness ("something good happens eventually"). This book covers only safety ("something bad never happens"). Safety is where most design bugs show up.
:::
