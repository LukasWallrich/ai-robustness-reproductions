# Pennington 2020 ADD cold audit

Release `pennington-2020-add-release-2` at commit
`79359f3fcb1dc9f7a58ae174cb203b2b1971f028`, audited on 2026-12-15 UTC.
The audit stopped in Phase 1. The README download command exhausted its
retries on an OSF request with HTTP 429. The separate inventory check
found 605 missing files.

## Host and versions

`openclaw` ran Ubuntu 24.04.4 LTS x86-64 with Linux 7.0.0-43-generic,
four logical CPUs, and 15 GiB RAM as displayed by `free -h`. The host
provided R 4.6.1 (2026-06-24), Matrix 1.7-6, MASS 7.3-66, nlme 3.1-171,
boot 1.3-32, ICU 74.2, OpenBLAS 0.3.26 (pthread), and LAPACK 3.12.0.
The locked pipeline ran with CPython 3.13.15, uv 0.12.17, and PyYAML
6.0.3. Other observed versions were GCC, G++, and GFortran 13.3.0,
GNU Make 4.3, CMake 3.28.3, glibc 2.39, Quarto 1.10.18, Typst 0.15.1
(9dfd3a08), Poppler 24.02.0, Git 2.43.0, OpenSSL 3.0.13, and Bash
5.2.21.

## Phase 1 — Integrity

All commands ran from `studies/pennington-2020-add`. The fresh worktree
had no raw data, study R libraries, or repository Python virtual
environment. No tracked files were rewritten during the checks.

`time make -n all` exited 0 in 0.004 s and printed the recipes for
verify, restore, analyses, concordance, verdicts, figures, and check
in that order. `time make verify` exited 0 in 0.470 s.

```text
uv run --project ../.. --locked python ../../scripts/lock_plan.py verify --study .
Using CPython 3.13.15
Creating virtual environment at: /home/lukas/.t3/worktrees/ai-repro-trial/t3-e8bd9ff9-82cb1e68c14ca5dc/.venv
warning: Failed to hardlink files; falling back to full copy. This may lead to degraded performance.
         If the cache and target directories are on different filesystems, hardlinking may not be supported.
         If this is intentional, set `export UV_LINK_MODE=copy` or use `--link-mode=copy` to suppress this warning.
Installed 1 package in 10ms
Lock verify complete for pennington-2020-add
uv run --project ../.. --locked python ../../scripts/cold_replay.py verify --study .
Manifest and replay coverage verified
```

Using `uv run --project ../.. --locked python -`, I parsed
`codecheck.yml` with `yaml.safe_load` and checked each manifest path
with `Path.is_file()`. All 11 existed. Both R lockfiles specify 4.6.1
and match the README. The analysis lock contains 103 packages and names
the 2026-12-01 Posit snapshot. The render lock contains 26 packages,
including the five report packages named in the README. The running
Python matched the repository's 3.13 pin and the README's 3.13.15
reference version. PyYAML matched its 6.0.3 pin in `uv.lock`.

I ran the README shell blocks verbatim by extracting them from the
Markdown. The command was

```sh
time bash -o pipefail -c 'sed -n "/^uv run --project .*python - <<.PY./,/^PY$/p" README.md | bash -e'
```

The download stalled at 402 raw files for several minutes. A diagnostic
GET using the README user agent and the first missing inventory URL at
the time gave the following response.

```text
https://osf.io/download/5e147beb7545840203fa1d16/ <HTTPError 429: 'Too Many Requests'> Retry-After: None
X-RateLimit-Limit: None
X-RateLimit-Remaining: None
X-RateLimit-Reset: None
```

Some transfers resumed before the end of the run. I sent
`kill -INT 650967` after 6 minutes and 24 seconds. The traceback showed
that a download worker had already exhausted its retries and that
the executor was waiting for the remaining requests during exception
handling. I sent a second SIGINT to stop the remaining workers during
interpreter shutdown. The shell exited 130 after 6m34.875s. The second
README block was skipped by `bash -e` and run separately below.

```text
Traceback (most recent call last):
  File "<stdin>", line 66, in <module>
  File "/home/lukas/.local/share/uv/python/cpython-3.13.15-linux-x86_64-gnu/lib/python3.13/concurrent/futures/_base.py", line 453, in result
    return self.__get_result()
           ~~~~~~~~~~~~~~~~~^^
  File "/home/lukas/.local/share/uv/python/cpython-3.13.15-linux-x86_64-gnu/lib/python3.13/concurrent/futures/_base.py", line 402, in __get_result
    raise self._exception
  File "/home/lukas/.local/share/uv/python/cpython-3.13.15-linux-x86_64-gnu/lib/python3.13/concurrent/futures/thread.py", line 59, in run
    result = self.fn(*self.args, **self.kwargs)
  File "<stdin>", line 36, in fetch_group
  File "/home/lukas/.local/share/uv/python/cpython-3.13.15-linux-x86_64-gnu/lib/python3.13/urllib/request.py", line 189, in urlopen
    return opener.open(url, data, timeout)
           ~~~~~~~~~~~^^^^^^^^^^^^^^^^^^^^
  File "/home/lukas/.local/share/uv/python/cpython-3.13.15-linux-x86_64-gnu/lib/python3.13/urllib/request.py", line 495, in open
    response = meth(req, response)
  File "/home/lukas/.local/share/uv/python/cpython-3.13.15-linux-x86_64-gnu/lib/python3.13/urllib/request.py", line 604, in http_response
    response = self.parent.error(
        'http', request, response, code, msg, hdrs)
  File "/home/lukas/.local/share/uv/python/cpython-3.13.15-linux-x86_64-gnu/lib/python3.13/urllib/request.py", line 533, in error
    return self._call_chain(*args)
           ~~~~~~~~~~~~~~~~^^^^^^^
  File "/home/lukas/.local/share/uv/python/cpython-3.13.15-linux-x86_64-gnu/lib/python3.13/urllib/request.py", line 466, in _call_chain
    result = func(*args)
  File "/home/lukas/.local/share/uv/python/cpython-3.13.15-linux-x86_64-gnu/lib/python3.13/urllib/request.py", line 613, in http_error_default
    raise HTTPError(req.full_url, code, msg, hdrs, fp)
urllib.error.HTTPError: HTTP Error 429: Too Many Requests

During handling of the above exception, another exception occurred:

Traceback (most recent call last):
  File "<stdin>", line 63, in <module>
  File "/home/lukas/.local/share/uv/python/cpython-3.13.15-linux-x86_64-gnu/lib/python3.13/concurrent/futures/_base.py", line 653, in __exit__
    self.shutdown(wait=True)
    ~~~~~~~~~~~~~^^^^^^^^^^^
  File "/home/lukas/.local/share/uv/python/cpython-3.13.15-linux-x86_64-gnu/lib/python3.13/concurrent/futures/thread.py", line 239, in shutdown
    t.join()
    ~~~~~~^^
  File "/home/lukas/.local/share/uv/python/cpython-3.13.15-linux-x86_64-gnu/lib/python3.13/threading.py", line 1095, in join
    self._handle.join(timeout)
    ~~~~~~~~~~~~~~~~~^^^^^^^^^
KeyboardInterrupt
Exception ignored on threading shutdown:
Traceback (most recent call last):
  File "/home/lukas/.local/share/uv/python/cpython-3.13.15-linux-x86_64-gnu/lib/python3.13/threading.py", line 1537, in _shutdown
    atexit_call()
  File "/home/lukas/.local/share/uv/python/cpython-3.13.15-linux-x86_64-gnu/lib/python3.13/threading.py", line 1508, in <lambda>
    _threading_atexits.append(lambda: func(*arg, **kwargs))
  File "/home/lukas/.local/share/uv/python/cpython-3.13.15-linux-x86_64-gnu/lib/python3.13/concurrent/futures/thread.py", line 31, in _python_exit
    t.join()
  File "/home/lukas/.local/share/uv/python/cpython-3.13.15-linux-x86_64-gnu/lib/python3.13/threading.py", line 1095, in join
    self._handle.join(timeout)
    ~~~~~~~~~~~~~~~~~^^^^^^^^^
KeyboardInterrupt:

real	6m34.875s
user	0m6.212s
sys	0m1.312s
```

I extracted and ran the README inventory verification block verbatim.

```sh
time bash -o pipefail -c 'sed -n "/^uv run --project .*python - <<.PY./,/^PY$/p" README.md | awk "/^uv run/ { block++ } block == 2" | bash -e'
```

Exit 1. A separate count over `intake/inventory.json` confirmed that 660
of 1,263 raw files matched both size and SHA-256, 603 raw files were
missing, and both intake PDFs were missing. Every available inventory
entry matched its recorded digest and size.

```text
MISSING data/raw/Raw MATLAB Data/052MG_ACQ.mat
MISSING data/raw/Raw MATLAB Data/054IT_AUDIT.mat
MISSING data/raw/Raw MATLAB Data/054IT_DMQ.mat
MISSING data/raw/Raw MATLAB Data/055MP_AUDIT.mat
MISSING data/raw/Raw MATLAB Data/055MP_DMQ.mat
MISSING data/raw/Raw MATLAB Data/056RG_ACQ.mat
MISSING data/raw/Raw MATLAB Data/056RG_AUDIT.mat
MISSING data/raw/Raw MATLAB Data/056RG_DMQ.mat
MISSING data/raw/Raw MATLAB Data/056RG_VisualSearch.mat
MISSING data/raw/Raw MATLAB Data/057CF_ACQ.mat
MISSING data/raw/Raw MATLAB Data/057CF_AUDIT.mat
MISSING data/raw/Raw MATLAB Data/057CF_DMQ.mat
MISSING data/raw/Raw MATLAB Data/057CF_VisualSearch.mat
MISSING data/raw/Raw MATLAB Data/058JH_ACQ.mat
MISSING data/raw/Raw MATLAB Data/058JH_AUDIT.mat
MISSING data/raw/Raw MATLAB Data/058JH_DMQ.mat
MISSING data/raw/Raw MATLAB Data/058JH_VisualSearch.mat
MISSING data/raw/Raw MATLAB Data/059TE_ACQ.mat
MISSING data/raw/Raw MATLAB Data/059TE_AUDIT.mat
MISSING data/raw/Raw MATLAB Data/059TE_DMQ.mat
605 file(s) failed verification

real	0m0.080s
user	0m0.053s
sys	0m0.031s
```

## Phases 2–4 — Restore, documents, and recomputation

The Phase 1 failure blocked restore, runtime isolation checks, document
checks and visual inspection, and recomputation. Replay comparison,
regenerated digests, reproducibility gates, and regenerated verdict
labels are therefore unevaluated. The deposited verdicts mark all four
claim labels and all 13 check labels as computed. The nine choice
positions B1–B9 come from the fixed judgements input. I confirmed
`/tmp/pennington-2020-add-reference-2` was absent. This audit produced
no regenerated output archive.

COLD AUDIT: FAIL
