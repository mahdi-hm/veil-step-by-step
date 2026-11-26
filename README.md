# Veil, step by step

A short, hands-on guide to [Veil](https://github.com/verse-lab/veil): model, check and prove state machines in Lean 4.

You build three models, one idea per chapter: a lock, two-phase commit, and a writer failover. Every Lean file builds. Every output box in the book was printed by Lean when the file ran.

Who it is for: engineers who know a little Lean 4 and want to model a protocol before writing its code.

## Read it

Download the built files from the Releases page, or build the book (see below):

- `veil-manual.pdf`: 6 x 8 in pages, for a 7-inch screen.
- `veil-manual-desktop.pdf`: US Letter, 1 in margins.
- `veil-manual.epub`: EPUB3, reflowable.

Or read the chapters as Markdown in `book/`.

## Versions used

| What | Version |
|---|---|
| Veil | [verse-lab/veil](https://github.com/verse-lab/veil), commit `7277d7f` (Lean 4.35.0). `main` also targets Lean 4.35.0, but this book was not rerun on it. |
| Lean | `leanprover/lean4:v4.35.0` |
| Solvers | cvc5 and Z3, shipped with Veil's build |

Other Veil versions may print different text or need small changes.

## Layout

- `book/`: chapters (`*.md`), Typst template, cover, EPUB CSS, Lean syntax file, Lua filter.
- `lean/VeilBook/`: every model in the book. `lean/outputs/`: what Lean printed for each.
- `lean/steps/`: the two-phase-commit proof, one helper invariant at a time. `lean/mistakes/`: files that are broken on purpose.
- `images/`: diagrams (`.dot` and `.png`), statechart pictures, cover.

## Run a model

Build Veil first (see its README). Then, from the Veil folder:

```sh
cd <your-veil-folder>
lake lean <path-to-this-repo>/lean/VeilBook/Lock.lean
```

Use `lake lean`, not `lake env lean`. The first one also loads Veil's native libraries, such as cvc5.

To run every model and refresh `lean/outputs/`:

```sh
lean/check.sh <your-veil-folder>
```

## Build the book

```sh
./build.sh      # needs pandoc and typst; set EPUBCHECK=/path/epubcheck.jar to validate the EPUB
```

Code and output boxes are pulled from the files in `lean/` at build time, so the book cannot drift from the models. The build does not rerun Lean. Run `lean/check.sh` first if you change a model.

## Not included

The statechart pictures in `images/charts/` were made with a local exporter that is not part of this repo.

## Status

A bounded `#model_check` is not a proof for all sizes. The book says so where it matters.

This book was written with AI assistance. Every Lean file was run, and every output box was printed by Lean. Found a mistake? Open an issue.

## License

- Text and images: [CC BY 4.0](LICENSE-TEXT).
- Lean code, scripts and build files: [Apache-2.0](LICENSE-CODE).
- `book/fonts/` carries its own license (`DejaVu-LICENSE.txt`).
- Veil is by its authors, under its own Apache-2.0 license. This book is not part of Veil and is not endorsed by its authors.
