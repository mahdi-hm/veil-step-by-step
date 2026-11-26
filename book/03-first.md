# Your first model: a lock

Here is the whole model. It is the lock from Chapter 2, for any number of clients.

```{.lean include="../lean/VeilBook/Lock.lean"}
```

Now we go through it, one block at a time.

## The header

```{.lean include="../lean/VeilBook/Lock.lean" lines="1-7"}
```

`module` turns on Lean's module system. It must come first. `public import Veil` brings in the Veil language. It is `public` because the model exports definitions that mention Veil's own types.

`veil module Lock` opens a Veil module named `Lock`. In Lean terms it is a namespace. It ends with `end Lock`.

## Types

```{.lean include="../lean/VeilBook/Lock.lean" from="type client" to="type client"}
```

`type client` declares a type with no structure. We do not say how many clients there are.

When Veil **proves** a rule, it proves it for every possible `client` type, of any size. When Veil **model checks**, you give a concrete type, such as `Fin 3`.

`type` also gives `client` equality and a default value. Veil needs both to run the model.

## State

```{.lean include="../lean/VeilBook/Lock.lean" from="individual free" to="#gen_state"}
```

There are three kinds of state.

| Kind | Example | Meaning |
|---|---|---|
| `individual` | `individual free : Bool` | One value |
| `relation` | `relation holds : client → Bool` | A set: which clients hold the lock |
| `function` | `function rs : rm → rmState` | One value per element (Chapter 6) |

Make relations `Bool`-valued, not `Prop`-valued. A `Bool` can be computed, so the model checker can run the model.

`#gen_state` collects these fields into one `State` type. Declare all state before it.

## The initial state

```{.lean include="../lean/VeilBook/Lock.lean" from="after_init" to="}"}
```

`after_init` sets the start state. Read `holds C := false` as "for every client `C`, `holds C` is false".

::: key
In Veil, a **capital** variable that is not bound is quantified with `∀`. This works in `after_init`, `safety`, and `invariant`. `holds C := false` means `∀ C, holds C := false`.
:::

## Actions

```{.lean include="../lean/VeilBook/Lock.lean" from="action acquire" to="}"}
```

```{.lean include="../lean/VeilBook/Lock.lean" from="action release" to="}"}
```

An action is one atomic step. Its arguments range over their types. So `acquire (c : client)` stands for one step per client.

`require free` is the guard. If `free` is false, `acquire` cannot run at all.

The body is a list of updates, in order. `holds c := true` changes the relation at one point. All other clients keep their value.

::: tip
An action body is an extended Lean `do` block. You can use `let`, `if ... then ... else`, and `let mut`.
:::

## The rule

```{.lean include="../lean/VeilBook/Lock.lean" from="safety" to="safety"}
```

`safety [mutex]` names the rule `mutex`. With the capital-letter rule, it says: for all clients `A` and `B`, if both hold the lock, they are the same client.

## Finishing and checking

```{.lean include="../lean/VeilBook/Lock.lean" from="#gen_spec" to="#model_check"}
```

`#gen_spec` closes the model. Veil builds the transition system from everything above it. Every check comes after it.

`#model_check` takes two arguments in braces:

1. Concrete types for the module's `type`s: here, 3 clients.
2. Values for `immutable` fields. This model has none, so it is `{ }`.

## Run it

```sh
cd <your-veil-folder>
lake lean <path-to-this-book>/lean/VeilBook/Lock.lean
```

Lean prints:

```{.text include="../lean/outputs/Lock.out"}
```

Four states: the lock is free, or one of the 3 clients holds it. None breaks `mutex`.

Here is the same model as a statechart, drawn by the `veil-statechart` skill from 2 clients.

![The lock, as drawn from the model's real state graph.](../images/charts/lock.png){width=3.6in}

::: warning
"No violation" covers only the instance you gave. Here that is 3 clients. Chapter 5 proves the rule for any number.
:::
