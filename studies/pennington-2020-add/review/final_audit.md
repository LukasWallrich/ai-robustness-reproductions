# Pennington 2020 ADD cold audit

I audited release tag `pennington-2020-add-release` at commit
`3ccc6672aae865a9ccddc47a172c896b343858cb`. The audit stopped in Phase 1.
Both README commands for raw inputs fail during Python parsing.

## Host and versions

The host was `openclaw`, running Ubuntu 24.04.4 LTS x86-64 with Linux
7.0.0-43-generic, four logical CPUs, and 15 GiB RAM as reported by
`free -h`. The host provided R 4.6.1 (2026-06-24), Matrix 1.7-6,
MASS 7.3-66, nlme 3.1-171, boot 1.3-32, ICU 74.2, LAPACK 3.12.0, and
the OpenBLAS pthread backend. The locked pipeline command ran with CPython
3.13.15, uv 0.12.17, and PyYAML 6.0.3. Other observed versions were
GCC, G++, and GFortran 13.3.0, Make 4.3, CMake 3.28.3, glibc 2.39,
Quarto 1.10.18, Typst 0.15.1 (9dfd3a08), Poppler 24.02.0, Git 2.43.0,
OpenSSL 3.0.13, and Bash 5.2.21.

## Phase 1 — Integrity

I ran the commands from `studies/pennington-2020-add` before rewriting
any tracked results. `make -n all` exited 0 and printed the verify,
restore, analyses, concordance, verdicts, figures, and check commands in
that order. `time make verify` exited 0 in 0.454 s.

```text
uv run --project ../.. --locked python ../../scripts/lock_plan.py verify --study .
Using CPython 3.13.15
Creating virtual environment at: /home/lukas/.t3/worktrees/ai-repro-trial/t3-6b89e48f-f7b906feda4b5d87/.venv
warning: Failed to hardlink files; falling back to full copy. This may lead to degraded performance.
         If the cache and target directories are on different filesystems, hardlinking may not be supported.
         If this is intentional, set `export UV_LINK_MODE=copy` or use `--link-mode=copy` to suppress this warning.
Installed 1 package in 13ms
Lock verify complete for pennington-2020-add
uv run --project ../.. --locked python ../../scripts/cold_replay.py verify --study .
Manifest and replay coverage verified

real	0m0.454s
user	0m0.354s
sys	0m0.091s
```

I used `uv run --project ../.. --locked python -` to parse
`codecheck.yml` with `yaml.safe_load`, check each manifest path
with `Path.is_file()`, and read the lockfiles. All 11 manifest paths
existed. Both R lockfiles specify R 4.6.1 and contain 103 analysis packages
and 26 render packages, respectively. The analysis lockfile and
`env/restore.sh` use the same 2026-12-01 Posit CRAN snapshot. The
restore script specifies its Ubuntu Noble binary endpoint. The repository
`.python-version` specifies 3.13, and the locked Python command used
3.13.15 and the PyYAML 6.0.3 pin from `uv.lock`.

The fresh worktree had no `data/raw/` directory. I ran the download command
verbatim from the README.

```sh
uv run --project ../.. --locked python -c '
import hashlib, json, pathlib, time, urllib.request
inv = json.loads(pathlib.Path("intake/inventory.json").read_text())
for item in inv["files"]:
    p = pathlib.Path(item["path"])
    if p.is_file() and hashlib.sha256(p.read_bytes()).hexdigest() == item["sha256"]:
        continue
    p.parent.mkdir(parents=True, exist_ok=True)
    for attempt in range(4):
        try:
            req = urllib.request.Request(item["source"], headers={"User-Agent": "ai-repro-study-fetch/1.0"})
            with urllib.request.urlopen(req, timeout=60) as r:
                p.write_bytes(r.read())
            break
        except Exception:
            if attempt == 3:
                raise
            time.sleep(2 ** attempt)
print(f"Retrieved/verified {len(inv[\"files\"])} entries from {inv[\"repository\"]}")
'
```

Exit 1 in 0.035 s.

```text
  File "<string>", line 19
    print(f"Retrieved/verified {len(inv[\"files\"])} entries from {inv[\"repository\"]}")
                                         ^
SyntaxError: unexpected character after line continuation character
```

I ran the separate inventory verification command verbatim to check whether
it could read the inventory.

```sh
uv run --project ../.. --locked python -c '
import hashlib, json, pathlib, sys
inv = json.loads(pathlib.Path("intake/inventory.json").read_text())
bad = []
for item in inv["files"]:
    p = pathlib.Path(item["path"])
    if not p.is_file():
        bad.append(f"MISSING {item[\"path\"]}")
    elif p.stat().st_size != item["size"] or hashlib.sha256(p.read_bytes()).hexdigest() != item["sha256"]:
        bad.append(f"MISMATCH {item[\"path\"]}")
if bad:
    sys.exit("\n".join(bad[:20]) + f"\n{len(bad)} file(s) failed verification")
print(f"Verified all {len(inv[\"files\"])} files against intake/inventory.json")
'
```

Exit 1 in 0.035 s.

```text
  File "<string>", line 8
    bad.append(f"MISSING {item[\"path\"]}")
                                ^
SyntaxError: unexpected character after line continuation character
```

The shell preserves the backslashes inside the single-quoted `python -c`
argument, and Python rejects the escaped quotes in the f-string
expressions. Both failures precede file access. The raw input download
and inventory digest verification therefore remain outstanding.

## Phases 2–4

The Phase 1 failure stopped the audit before `make restore`, runtime
isolation checks, `make check`, PDF inspection, and the post-document
`make verify`. No recomputation or comparison ran, so there are no
regenerated digests, applied comparison exceptions, or verdict stability
results. The reference directory and saved attempt directory were absent.

COLD AUDIT: FAIL
