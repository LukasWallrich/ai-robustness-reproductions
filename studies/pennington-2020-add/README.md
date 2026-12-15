# pennington-2020-add: robustness reproduction

[[TO DRAFT: original article citation with verified DOI, original materials identifier, and one paragraph on what this directory contains.]]

## Requirements

[[TO DRAFT: reference host and operating system, R and Python versions, compilers or backends with paths and versions, Quarto and Poppler, and isolated runtime invocation prefixes (R: `R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library"` and `"$PWD/env/render/library"`; Python: `PYTHONPATH= uv run --project env --locked python`). State what the host must already provide.]] The pipeline tools run with `uv` from the repository root lockfile.

## Commands

Run from this directory.

```sh
make verify     # lock tag, manifest and coverage; read-only, run first
make restore    # pinned report library and analysis runtime
make check      # render all six outputs (including manuscript_with_supplement.pdf) and prose audit
make reproduce  # regenerate every result, label, figure and document
```

[[TO DRAFT: expected duration for scheduling only (noting that R `make restore` builds without the host renv cache so initial compiles can be long, whereas Python uses `uv sync --locked`, reusing the hash-verified uv download cache), checkpoints and how to resume an interrupted run.]]

## Inputs and generated outputs

`replay.json` lists what is regenerated, what is kept during a replay, and every comparison that is not exact, with its reason. Labels with executable rules are always recomputed. `review/judgements.json` holds model judgements and is a fixed input. `data/raw/` and `original/` are never tracked in Git. [[TO DRAFT: commands, or exact manual steps where the source needs a login, that retrieve them, and the command that checks every file against the SHA-256 digests in intake/inventory.json.]]

## Cold replay

```sh
make verify
make restore
make check && git checkout -- .
uv run --project ../.. --locked python ../../scripts/cold_replay.py snapshot --study . --reference /tmp/pennington-2020-add-reference
# retrieve and verify the raw inputs first (see Inputs)
make reproduce
uv run --project ../.. --locked python ../../scripts/cold_replay.py compare --study . --reference /tmp/pennington-2020-add-reference
```
