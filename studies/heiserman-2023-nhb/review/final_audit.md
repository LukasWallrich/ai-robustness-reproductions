# Cold audit

I audited commit `b46205430505363b224f72be076a685567259ed2` (tag
`heiserman-2023-nhb-release`) from a clean worktree on 12 December 2026.
The README's checksum command failed to parse in Python. Independent SHA-256
checks matched all six inventory entries and all four copies under
`original/`. The documented integrity gate still failed.

## Host and versions

- `openclaw`, Ubuntu 24.04.4 LTS, Linux 7.0.0-43-generic x86_64, glibc
  2.39, 4 CPUs, 15.5 GiB RAM.
- CPython 3.13.15, uv 0.12.17, PyYAML 6.0.3, and host Rscript 4.6.1.
- GCC, G++, and GFortran 13.3.0, GNU Make 4.3, CMake 3.28.3,
  pkg-config 1.8.1, and installed OpenBLAS 0.3.26 (pthread).
- Quarto 1.10.18, Typst 0.15.1 (9dfd3a08), Poppler 24.02.0,
  Git 2.43.0, and OpenSSL 3.0.13.

## 1. Integrity

`make -n all` exited 0 in under 0.01 s and printed the verify, restore,
analysis, verdict, figure, and document commands. `make verify` exited 0
in 0.54 s and printed `Lock verify complete for heiserman-2023-nhb` and
`Manifest and replay coverage verified`.

Using `uv run --project ../.. --locked python -`, I parsed
`codecheck.yml` with `yaml.safe_load` and confirmed that all six
`manifest[].file` paths are files. I read both R lockfiles with
`json.loads`. They pin R 4.6.1, and the analysis lock pins TMB 1.9.23
and nloptr 2.2.1, matching the README. The README's Python 3.13 matches
the root `.python-version` pin. The root `uv.lock` allows Python
3.11 or newer, and the locked invocation selected Python 3.13.15.

The README's download and copy commands all exited successfully in
5.39 s. I ran these in the study directory.

~~~sh
mkdir -p data/raw/upstream original
curl -fL "https://osf.io/download/qjmgb/" -o "data/raw/upstream/combined data OSF.dta"
curl -fL "https://osf.io/download/2upky/" -o "data/raw/upstream/manager survey data OSF.dta"
curl -fL "https://osf.io/download/jgpty/" -o "data/raw/upstream/replication code.do"
curl -fL "https://static-content.springer.com/esm/art%3A10.1038%2Fs41562-023-01703-9/MediaObjects/41562_2023_1703_MOESM4_ESM.xlsx" \
  -o "data/raw/upstream/41562_2023_1703_MOESM4_ESM.xlsx"
cp "data/raw/upstream/combined data OSF.dta" "data/raw/combined data OSF.dta"
cp "data/raw/upstream/manager survey data OSF.dta" "data/raw/manager survey data OSF.dta"
cp data/raw/upstream/* original/
~~~

The following command, run verbatim from the README, exited 1 in 0.06 s.

~~~sh
uv run --project ../.. --locked python -c '
import hashlib, json
from pathlib import Path
inv = json.loads(Path("intake/inventory.json").read_text())
for entry in inv["files"]:
    p = Path(entry["path"])
    assert p.is_file(), f"Missing {p}"
    got = hashlib.sha256(p.read_bytes()).hexdigest()
    assert got == entry["sha256"], f"Digest mismatch for {p}: {got} != {entry[\"sha256\"]}"
    print("OK", p)
for name in ("combined data OSF.dta", "manager survey data OSF.dta", "replication code.do", "41562_2023_1703_MOESM4_ESM.xlsx"):
    src = Path("data/raw/upstream") / name
    dst = Path("original") / name
    assert dst.is_file() and hashlib.sha256(src.read_bytes()).hexdigest() == hashlib.sha256(dst.read_bytes()).hexdigest(), f"Mismatch in {dst}"
    print("OK", dst)
'
~~~

~~~text
  File "<string>", line 9
    assert got == entry["sha256"], f"Digest mismatch for {p}: {got} != {entry[\"sha256\"]}"
                                                                               ^
SyntaxError: unexpected character after line continuation character
~~~

The shell preserves backslashes inside the single-quoted Python
argument. Python then encounters the invalid `\"sha256\"` expression
while parsing the f-string, before it reads any file. Assigning
`expected = entry["sha256"]` and interpolating `{expected}` would make
the documented command runnable.

For diagnosis, I ran the following with Bash `pipefail` enabled. Both
pipelines exited 0 and reported `OK` for each file in 0.02 s total.

~~~sh
jq -r '.files[] | "\(.sha256)  \(.path)"' intake/inventory.json | sha256sum -c
jq -r '.files[] | select(.path | startswith("data/raw/upstream/")) | "\(.sha256)  original/\(.path | split("/") | last)"' intake/inventory.json | sha256sum -c
~~~

## 2. Restore

Skipped after the integrity failure. Study-local package resolution and
child-process isolation remain unverified.

## 3. Documents

Skipped after the integrity failure. `make check`, PDF rasterisation
and visual inspection, and the post-render `make verify` remain
unverified. `git checkout -- .` exited 0 before the audit file was
written, and the tracked worktree was clean at that point.

## 4. Recompute

Skipped after the integrity failure. There are no generated-output
digests or verdict comparisons for this attempt. The reference directory
`/tmp/heiserman-2023-nhb-reference-1` did not exist at the cleanup check.

The release declares two ignored comparisons in `replay.json`. It
ignores all leaves of `results/render_receipt.json` because they
contain timestamps and digests of files with build metadata. It compares
the rendered text instead. It also ignores
`/environment/blas` in `results/repro_anchor.json` because the leaf
records a host-specific shared-library path for provenance. It declares
no toleranced leaves. No comparisons were exercised.

COLD AUDIT: FAIL
