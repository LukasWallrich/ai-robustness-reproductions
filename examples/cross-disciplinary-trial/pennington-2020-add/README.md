# pennington-2020-add: robustness reproduction

Robustness reproduction of Pennington, C. R., Shaw, D. J., Adams, J., Kavanagh, P., Reed, H., Robinson, M., Shave, E., & White, H. (2020), "Where's the wine? Heavy social drinkers show attentional bias towards alcohol in a visual conjunction search task," *Addiction*, *115*(9), 1650–1659 ([https://doi.org/10.1111/add.14997](https://doi.org/10.1111/add.14997)). Original materials are deposited on the Open Science Framework at [https://osf.io/46sn8/](https://osf.io/46sn8/) (CC BY 4.0; Pennington & Shaw, 2026-10-29; no OSF DOI assigned; preregistration AsPredicted #17720 / `72xd2`). The OSF deposit released open participant workbooks, trial-level MATLAB files, stimulus files, and Supporting Information S1 and S2, without original analysis scripts.

This directory contains the complete reproduction bundle: intake rights, codebooks, and cryptographic file inventory (`intake/`, `dossier/`); the pre-registered Tier 1 analysis plan, lock receipt, and post-lock triage (`protocol/`); two independent Methods-based R reconstructions (`analysis/01_anchor/`, `analysis/02_recode/`); eight registered robustness checks (`analysis/03_tier1/`), five post-registration diagnostics (`analysis/04_tier2/`), and figure scripts (`analysis/05_figures/`); pinned R analysis and report lockfiles (`env/`); saved JSON results, concordance tables, and verdicts (`results/`); independent code audit, editorial review, and reference-verification logs (`review/`); and Quarto manuscript and supplement sources plus all six rendered review outputs (`manuscript/`).

## Requirements

Reference host and system:

- **Host / OS:** `openclaw`, Ubuntu 24.04.4 LTS x86-64 (`Linux-7.0.0-43-generic-x86_64-with-glibc2.39`), 4 CPU cores, 15.5 GiB RAM.
- **Pinned R runtime (`env/renv.lock` and `env/render/renv.lock`):** R `4.6.1` (`/usr/bin/Rscript`, 2026-06-24), with host recommended packages `Matrix 1.7-6`, `MASS 7.3-66`, `nlme 3.1-171`, and `boot 1.3-32`. `env/renv.lock` pins 103 analysis packages from the Posit Package Manager CRAN snapshot (`https://packagemanager.posit.co/cran/__linux__/noble/2026-12-01`); `env/render/renv.lock` pins the separate report library (`knitr`, `rmarkdown`, `jsonlite`, `yaml`, `digest`).
- **Pinned pipeline Python runtime (repository `.python-version`):** Python `3.13` (`3.13.15`), managed via `uv 0.12.17` (`/home/lukas/.local/bin/uv`) against the repository root `uv.lock`.
- **Compilers, build tools, and math backends:** GNU `gcc` 13.3.0 (`/usr/bin/gcc`), `g++` 13.3.0 (`/usr/bin/g++`), `gfortran` 13.3.0 (`/usr/bin/gfortran`), GNU Make 4.3 (`/usr/bin/make`), CMake 3.28.3 (`/usr/bin/cmake`), glibc 2.39, ICU 74.2, OpenBLAS 0.3.26 (`/usr/lib/x86_64-linux-gnu/openblas-pthread/libopenblasp-r0.3.26.so`), and LAPACK 3.12.0 through R. `analysis/run.sh` pins `OPENBLAS_NUM_THREADS=1` and `OMP_NUM_THREADS=1`.
- **Document rendering and PDF utilities:** Quarto `1.10.18` (`/usr/local/bin/quarto`) with bundled Typst `0.15.1` (`9dfd3a08`, via `quarto typst`), Poppler `24.02.0` (`pdftotext`, `pdftoppm`, `pdfunite` in `/usr/bin/`), Git `2.43.0`, OpenSSL `3.0.13`, and Bash.

Isolated runtime invocation prefixes (run from this directory):

- Analysis scripts (R): `R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" Rscript --vanilla <script.R>`
- Report rendering (R): `R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/render/library" Rscript --vanilla <script.R>`
- Pipeline scripts (Python): `uv run --project ../.. --locked python ../../scripts/<tool.py>`

The host must already provide Bash, Git, GNU Make, `uv`, R `4.6.1` with its recommended packages and C/C++/Fortran build toolchain (for any source-compiled R packages), Quarto `1.10.18` (with bundled Typst), Poppler (`pdftotext`, `pdftoppm`, `pdfunite`), and HTTPS access to the Posit Package Manager CRAN snapshot, CRAN (`https://cloud.r-project.org`), and OSF (`https://osf.io/46sn8/`). MATLAB is not required; `R.matlab` reads all Level-5 `.mat` files directly. The pipeline tools run with `uv` from the repository root lockfile.

## Commands

Run from this directory.

```sh
make verify     # lock tag, manifest and coverage; read-only, run first
make restore    # pinned report library and analysis runtime
make check      # render all six outputs (including manuscript_with_supplement.pdf) and prose audit
make reproduce  # regenerate every result, label, figure and document
```

Expected durations on the reference 4-core host (for scheduling only; no command enforces a timeout):

- `make verify`: under 5 seconds (read-only lock, manifest, and coverage verification).
- `make restore`: restores `env/render/library` and the 103 locked analysis packages in `env/renv/library` with `RENV_CONFIG_CACHE_ENABLED=FALSE` and a fresh temporary `RENV_PATHS_ROOT`. Because R `make restore` disables the host `renv` cache, an initial cold restore from empty libraries may take roughly 3–10 minutes depending on network speed and whether any packages compile from source; re-running against populated libraries takes ~15–30 seconds to verify package versions and namespace loads. (Pipeline Python scripts use `uv` with the repository lockfile, reusing the hash-verified `uv` download cache.)
- `make check`: ~15–30 seconds (renders all six HTML, Typst PDF, DOCX, and combined PDF documents, runs the prose audit, and verifies saved verdicts).
- `make reproduce`: ~3–5 minutes total (`anchor.R` and `recode.R`: ~10–20 s; `analysis/03_tier1/run.R`: ~1.5–2 minutes, dominated by `T1-05`'s 5,000 random splits and 2,000 × 200 bootstrap resamples on 3 forked workers and `T1-06`'s 12,031-trial mixed models; `analysis/04_tier2/run.R`: ~1–1.5 minutes, dominated by `T2-05`'s within-order bootstrap; concordance, verdicts, figure generation, and `make check`: ~30 s). Peak RAM remains under ~1 GiB.

**Checkpoints and resuming an interrupted run:** `analysis/02_recode/recode.R` writes a temporary decoded trial checkpoint (`analysis/02_recode/trial_data_checkpoint.rds`), which `analysis/run.sh` removes on exit; never track or commit it. `analysis/03_tier1/run.R` writes each Tier 1 JSON atomically to `results/tier1/T1-XX.json` (marking `execution_status` `"pending"` before running and `"complete"` upon completion) and accepts individual check IDs to resume only incomplete checks, for example:

```sh
R_LIBS= R_LIBS_SITE=NULL R_LIBS_USER="$PWD/env/renv/library" OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 \
  /usr/bin/Rscript --vanilla analysis/03_tier1/run.R T1-05 T1-06
```

After completing any remaining Tier 1 checks, finish with `/usr/bin/Rscript --vanilla analysis/04_tier2/run.R` (under the same environment prefix), `verdict_engine.py concordance`, `verdict_engine.py verdicts`, `bash analysis/run.sh figures`, and `make check`, or simply re-run `make reproduce`.

## Inputs and generated outputs

`replay.json` lists what is regenerated, what is kept during a replay, and every comparison that is not exact, with its reason. Labels with executable rules are always recomputed. `review/judgements.json` holds model judgements and is a fixed input. `data/raw/` and `original/` are never tracked in Git (this study has no `original/` directory because no original analysis scripts were released; `intake/paper.pdf` and `intake/preregistration.pdf` are the OSF author-accepted manuscript and AsPredicted #17720 copies, while the paywalled Wiley Version of Record is not required).

All 1,265 intake files (1,263 files under `data/raw/` plus `intake/paper.pdf` and `intake/preregistration.pdf`, totalling 55,091,688 bytes) are publicly downloadable from [https://osf.io/46sn8/](https://osf.io/46sn8/) with no login required. Retrieve every missing file using `intake/inventory.json` (reusing any verified local sibling copy matching `(size, sha256)`, bulk-streaming the single-request OSF project ZIP archive when more than 10 unique files are missing so individual OSF requests stay well below OSF rate limits, sequentially downloading any remaining files from their recorded OSF URLs, and verifying byte size and SHA-256 digests before writing):

```sh
uv run --project ../.. --locked python - <<'PY'
import collections
import hashlib
import http.client
import json
import pathlib
import struct
import tempfile
import time
import urllib.error
import urllib.request
import zipfile
import zlib

UA = {"User-Agent": "ai-repro-study-fetch/1.0"}
ARCHIVE_URL = "https://files.osf.io/v1/resources/46sn8/providers/osfstorage/?zip="
WB_BASE = "https://files.osf.io/v1/resources/46sn8/providers/osfstorage/"

inv = json.loads(pathlib.Path("intake/inventory.json").read_text())
groups = collections.defaultdict(list)
sources = {}
for item in inv["files"]:
    key = (item["size"], item["sha256"])
    groups[key].append(pathlib.Path(item["path"]))
    sources.setdefault(key, item["source"])


def write_targets(paths, data):
    for p in paths:
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_bytes(data)


# 1. Reuse any already-verified local sibling copy matching (size, sha256)
need = {}
reused = 0
for key, paths in groups.items():
    size, expected_sha = key
    cached = None
    missing = []
    for p in paths:
        if p.is_file() and p.stat().st_size == size and hashlib.sha256(p.read_bytes()).hexdigest() == expected_sha:
            if cached is None:
                cached = p
        else:
            missing.append(p)
    if not missing:
        continue
    if cached is not None:
        write_targets(missing, cached.read_bytes())
        reused += 1
    else:
        need[key] = (sources[key], missing)


def iter_zip_members(zip_path):
    try:
        with zipfile.ZipFile(zip_path) as zf:
            for info in zf.infolist():
                if not info.is_dir():
                    yield zf.read(info)
            return
    except Exception:
        pass

    buf = zip_path.read_bytes()
    mv = memoryview(buf)
    n = len(buf)
    pos = 0
    while pos + 30 <= n:
        sig = buf[pos : pos + 4]
        if sig in (b"PK\x01\x02", b"PK\x05\x06"):
            break
        if sig != b"PK\x03\x04":
            nxt = buf.find(b"PK\x03\x04", pos)
            if nxt == -1:
                break
            pos = nxt
        _, flag, method, _, _, _, comp_size, uncomp_size, nlen, elen = struct.unpack_from("<HHHHHIIIHH", buf, pos + 4)
        data_start = pos + 30 + nlen + elen
        if data_start > n:
            break
        if method == 0:
            if flag & 0x08:
                search = data_start
                payload = None
                while True:
                    dd = buf.find(b"PK\x07\x08", search)
                    if dd == -1:
                        break
                    cand = buf[data_start:dd]
                    clen = len(cand)
                    if dd + 16 <= n:
                        dcrc, dc, du = struct.unpack_from("<III", buf, dd + 4)
                        if dc == clen and du == clen and (zlib.crc32(cand) & 0xFFFFFFFF) == dcrc:
                            payload = cand
                            pos = dd + 16
                            break
                    if dd + 24 <= n:
                        dcrc, dc, du = struct.unpack_from("<IQQ", buf, dd + 4)
                        if dc == clen and du == clen and (zlib.crc32(cand) & 0xFFFFFFFF) == dcrc:
                            payload = cand
                            pos = dd + 24
                            break
                    search = dd + 4
                if payload is None:
                    break
                yield payload
            else:
                if comp_size == 0xFFFFFFFF or uncomp_size == 0xFFFFFFFF:
                    extra = buf[pos + 30 + nlen : data_start]
                    ep = 0
                    while ep + 4 <= len(extra):
                        eid, esz = struct.unpack_from("<HH", extra, ep)
                        ep += 4
                        if eid == 0x0001 and ep + esz <= len(extra):
                            vals = struct.unpack_from(f"<{esz // 8}Q", extra, ep)
                            idx = 0
                            if uncomp_size == 0xFFFFFFFF and idx < len(vals):
                                uncomp_size = vals[idx]
                                idx += 1
                            if comp_size == 0xFFFFFFFF and idx < len(vals):
                                comp_size = vals[idx]
                            break
                        ep += esz
                if data_start + comp_size > n:
                    break
                yield buf[data_start : data_start + comp_size]
                pos = data_start + comp_size
        elif method == 8:
            dec = zlib.decompressobj(-15)
            chunks = []
            cur = data_start
            ok = True
            try:
                while not dec.eof and cur < n:
                    end = min(cur + 65536, n)
                    chunks.append(dec.decompress(mv[cur:end]))
                    cur = end
                if dec.eof:
                    chunks.append(dec.flush())
                else:
                    ok = False
            except zlib.error:
                ok = False
            if not ok:
                break
            payload = b"".join(chunks)
            yield payload
            pos = cur - len(dec.unused_data)
            comp_len = pos - data_start
            uncomp_len = len(payload)
            crc = zlib.crc32(payload) & 0xFFFFFFFF
            if flag & 0x08:
                if buf[pos : pos + 4] == b"PK\x07\x08":
                    if pos + 16 <= n and struct.unpack_from("<III", buf, pos + 4) == (crc, comp_len & 0xFFFFFFFF, uncomp_len & 0xFFFFFFFF):
                        pos += 16
                    elif pos + 24 <= n and struct.unpack_from("<IQQ", buf, pos + 4) == (crc, comp_len, uncomp_len):
                        pos += 24
                    else:
                        pos += 16
                elif pos + 12 <= n and struct.unpack_from("<III", buf, pos) == (crc, comp_len & 0xFFFFFFFF, uncomp_len & 0xFFFFFFFF):
                    pos += 12
                elif pos + 20 <= n and struct.unpack_from("<IQQ", buf, pos) == (crc, comp_len, uncomp_len):
                    pos += 20
                elif pos + 12 <= n:
                    pos += 12
                else:
                    break
        else:
            nxt = buf.find(b"PK\x03\x04", data_start)
            if nxt == -1:
                break
            pos = nxt


# 2. Bulk-stream the OSF project archive when >10 unique files are missing
from_archive = 0
if len(need) > 10:
    with tempfile.NamedTemporaryFile(suffix=".zip", delete=False) as tf:
        tmp_zip = pathlib.Path(tf.name)
    try:
        for attempt in range(3):
            got = 0
            try:
                req = urllib.request.Request(ARCHIVE_URL, headers=UA)
                with urllib.request.urlopen(req, timeout=120) as resp, tmp_zip.open("wb") as out:
                    while True:
                        try:
                            chunk = resp.read(65536)
                        except http.client.IncompleteRead as exc:
                            if exc.partial:
                                out.write(exc.partial)
                                got += len(exc.partial)
                            break
                        if not chunk:
                            break
                        out.write(chunk)
                        got += len(chunk)
                break
            except (urllib.error.URLError, http.client.HTTPException, TimeoutError, OSError):
                if got > 0 or attempt == 2:
                    break
                time.sleep(float(2 ** (attempt + 1)))
        if tmp_zip.is_file() and tmp_zip.stat().st_size > 0:
            for payload in iter_zip_members(tmp_zip):
                key = (len(payload), hashlib.sha256(payload).hexdigest())
                if key in need:
                    _, missing = need.pop(key)
                    write_targets(missing, payload)
                    from_archive += 1
                    if not need:
                        break
    finally:
        tmp_zip.unlink(missing_ok=True)


# 3. Sequentially fetch any remaining missing unique files with polite spacing and backoff
def candidate_urls(source):
    urls = [source]
    fid = source.rstrip("/").rsplit("/", 1)[-1]
    if len(fid) == 24 and all(c in "0123456789abcdef" for c in fid.lower()):
        urls.append(WB_BASE + fid)
    return urls


def fetch_one(source, size, expected_sha):
    urls = candidate_urls(source)
    url_idx = 0
    for attempt in range(8):
        url = urls[url_idx]
        req = urllib.request.Request(url, headers=UA)
        try:
            with urllib.request.urlopen(req, timeout=60) as resp:
                payload = resp.read()
            if len(payload) != size or hashlib.sha256(payload).hexdigest() != expected_sha:
                raise ValueError(f"Digest/size mismatch for {url}")
            return payload
        except urllib.error.HTTPError as exc:
            if exc.code == 429 and len(urls) > 1:
                url_idx = (url_idx + 1) % len(urls)
            elif exc.code != 429 and exc.code < 500:
                if url_idx > 0:
                    url_idx = 0
                else:
                    raise
            if attempt == 7:
                raise
            retry_after = exc.headers.get("Retry-After") if exc.headers else None
            base_delay = float(min(2 ** (attempt + 1), 60))
            try:
                delay = max(float(retry_after), base_delay) if retry_after else base_delay
            except ValueError:
                delay = base_delay
            time.sleep(min(delay, 60.0))
        except (urllib.error.URLError, http.client.HTTPException, TimeoutError, OSError, ValueError):
            if attempt == 7:
                raise
            time.sleep(float(min(2 ** (attempt + 1), 60)))
    raise RuntimeError(f"Exhausted retries for {source}")


from_direct = 0
for idx, (key, (source, missing)) in enumerate(sorted(need.items(), key=lambda kv: kv[1][0])):
    if idx > 0:
        time.sleep(0.3)
    size, expected_sha = key
    payload = fetch_one(source, size, expected_sha)
    write_targets(missing, payload)
    from_direct += 1

print(
    f"Retrieved/verified {len(inv['files'])} entries "
    f"({len(groups)} unique sources; {reused} local-reused, "
    f"{from_archive} from archive, {from_direct} direct) from {inv['repository']}"
)
PY
```

Verify every retrieved file's byte size and SHA-256 digest against `intake/inventory.json`:

```sh
uv run --project ../.. --locked python - <<'PY'
import hashlib
import json
import pathlib
import sys

inv = json.loads(pathlib.Path("intake/inventory.json").read_text())
bad = []
for item in inv["files"]:
    p = pathlib.Path(item["path"])
    if not p.is_file():
        bad.append(f"MISSING {item['path']}")
    elif p.stat().st_size != item["size"] or hashlib.sha256(p.read_bytes()).hexdigest() != item["sha256"]:
        bad.append(f"MISMATCH {item['path']}")
if bad:
    sys.exit("\n".join(bad[:20]) + f"\n{len(bad)} file(s) failed verification")
print(f"Verified all {len(inv['files'])} files against intake/inventory.json")
PY
```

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
