---
title: "Veil, step by step"
subtitle: "Model, check, and prove state machines in Lean 4"
author: "Mahdi Hosseini"
date: "November 2026"
lang: en-US
cover-image: ../images/cover.png
toc: true
toc-depth: 1
---

# About this book {.unnumbered}

This book teaches Veil by building three models: a lock, two-phase commit, and a writer failover. Each chapter adds one idea.

You should know a little Lean 4: what a type is, what `→` and `∀` mean, and how to read a `structure`. You do not need to know SMT solvers or model checkers.

Every Lean file in this book builds. Every output box was printed by Lean when the file ran. Nothing was typed by hand.

| What | Version used |
|---|---|
| Veil | commit `7277d7f` (Oct 21, 2026) |
| Veil source | `verse-lab/veil`, commit `7277d7f` (Lean 4.35.0). `main` also targets 4.35.0, but this book was not rerun on it. |
| Lean | `leanprover/lean4:v4.35.0` |
| Solvers | cvc5 and Z3, shipped with Veil's build |

The models live in `lean/VeilBook/`. To run one:

```sh
cd <your-veil-folder>
lake lean <path-to-this-book>/lean/VeilBook/Lock.lean
```

Use `lake lean`, not `lake env lean`. The first one also loads Veil's native libraries, such as cvc5.

To run all of them and save their outputs, use `lean/check.sh`.

::: note
Veil prints emoji check and cross marks. E-reader fonts often lack emoji, so the EPUB shows them as plain ✓ and ✗. The PDF shows them as Veil printed them.
:::
