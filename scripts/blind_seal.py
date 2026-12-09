#!/usr/bin/env python3
"""Seal raw study files, or restore them after verifying the Tier 1 lock.

An AES-256-CBC/PBKDF2 encrypted tar stream is authenticated together with the file
inventory using HMAC-SHA256. Verification is mandatory before plaintext removal.
"""
import argparse
from contextlib import contextmanager
import hashlib
import hmac
import json
import os
from pathlib import Path, PurePosixPath
import secrets
import shutil
import stat
import subprocess
import tarfile
import tempfile

from update_tasks import read_json, save_json, sha, study_lock


def verify_tier1_lock(root):
    state = root / "state" / "pipeline.json"
    if state.is_file() and read_json(state).get("pipeline") == "1.0":
        from lock_plan import verify
        verify(root)
        return
    # Historical prototypes: a YAML-card receipt, or a tag holding the plan.
    lock_json = root / "protocol" / "LOCK.json"
    if lock_json.exists():
        from archive.freeze_lock import verify
        verify(root)
        return
    plan = root / "protocol" / "tier1_plan.md"
    if not plan.is_file() or plan.stat().st_size == 0:
        raise ValueError("neither protocol/LOCK.json nor protocol/tier1_plan.md exists")
    tag = f"{root.name}-tier1-lock"
    repo_proc = subprocess.run(["git", "-C", str(root), "rev-parse", "--show-toplevel"],
                               capture_output=True, text=True)
    if repo_proc.returncode != 0:
        raise ValueError("study is not inside a git repository for tag verification")
    repo_root = Path(repo_proc.stdout.strip())
    rel_plan = plan.resolve().relative_to(repo_root.resolve()).as_posix()
    tag_proc = subprocess.run(["git", "-C", str(repo_root), "show", f"{tag}:{rel_plan}"],
                              capture_output=True)
    if tag_proc.returncode != 0:
        raise ValueError(f"git tag {tag} missing or does not contain {rel_plan}")
    if hashlib.sha256(tag_proc.stdout).hexdigest() != sha(plan):
        raise ValueError(f"protocol/tier1_plan.md differs from git tag {tag}")


def get_key(root, path, create):
    path = path.expanduser().absolute()
    repo = subprocess.run(["git", "-C", str(root), "rev-parse", "--show-toplevel"],
                          capture_output=True, text=True)
    exclusions = [root, Path(__file__).resolve().parents[1]]
    if repo.returncode == 0:
        exclusions.append(Path(repo.stdout.strip()))
    if any(path.resolve().is_relative_to(p) for p in exclusions):
        raise ValueError("the key must be stored outside the repository and study")
    if create:
        path.parent.mkdir(mode=0o700, parents=True, exist_ok=True)
        try:
            fd = os.open(path, os.O_CREAT | os.O_EXCL | os.O_WRONLY, 0o600)
        except FileExistsError:
            pass
        else:
            with os.fdopen(fd, "wb") as stream:
                stream.write(secrets.token_hex(32).encode() + b"\n")
    mode = path.lstat().st_mode
    if not stat.S_ISREG(mode) or stat.S_IMODE(mode) != 0o600:
        raise ValueError("the key must be a regular file with mode 0600")
    if len(path.read_bytes().strip()) < 32:
        raise ValueError("invalid or truncated key")
    return path


def inventory(folder):
    if folder.is_symlink() or not folder.is_dir():
        raise ValueError("raw data directory missing or symlinked")
    files, dirs = {}, []
    for path in sorted(folder.rglob("*")):
        name = path.relative_to(folder).as_posix()
        if path.is_symlink() or not (path.is_dir() or path.is_file()):
            raise ValueError(f"unsupported raw entry: {name}")
        if path.is_dir():
            dirs.append(name)
        else:
            files[name] = sha(path)
    return {"files": files, "directories": dirs}


def authenticate(enc, manifest, key):
    mac_key = hmac.digest(key.read_bytes(), b"ai-repro manifest and ciphertext v1", "sha256")
    mac = hmac.new(mac_key, digestmod="sha256")
    mac.update(json.dumps(manifest, sort_keys=True, separators=(",", ":")).encode() + b"\0")
    with enc.open("rb") as stream:
        while block := stream.read(1024 * 1024):
            mac.update(block)
    return mac.hexdigest()


@contextmanager
def cipher(path, key, decrypt=False):
    cmd = ["openssl", "enc", "-aes-256-cbc", "-pbkdf2", "-iter", "100000", "-pass", f"file:{key}"]
    if decrypt:
        cmd.extend(["-d", "-in", str(path)])
    else:
        cmd.extend(["-salt", "-out", str(path)])
    with subprocess.Popen(cmd, stdin=None if decrypt else subprocess.PIPE,
                          stdout=subprocess.PIPE if decrypt else None, stderr=subprocess.PIPE) as process:
        pipe = process.stdout if decrypt else process.stdin
        try:
            yield pipe
        finally:
            pipe.close()
            err = process.stderr.read().decode(errors="replace").strip()
            if process.wait():
                raise ValueError(f"openssl failed: {err}")


def restore(enc, manifest, key, dest):
    meta = dict(manifest)
    signature = meta.pop("hmac_sha256", "")
    if not hmac.compare_digest(authenticate(enc, meta, key), signature):
        raise ValueError("sealed archive or manifest authentication failed")
    dest.mkdir(mode=0o700)
    with cipher(enc, key, decrypt=True) as stream:
        with tarfile.open(fileobj=stream, mode="r|") as archive:
            for member in archive:
                name = PurePosixPath(member.name)
                if name.is_absolute() or ".." in name.parts or not name.parts:
                    raise ValueError("unsafe archive member")
                out = dest / name
                if member.isdir() and member.name in meta["directories"]:
                    out.mkdir(parents=True, exist_ok=True)
                elif member.isfile() and member.name in meta["files"]:
                    out.parent.mkdir(parents=True, exist_ok=True)
                    with archive.extractfile(member) as src, out.open("xb") as target:
                        shutil.copyfileobj(src, target)
                else:
                    raise ValueError(f"unexpected archive entry: {name}")
        # Consume remaining tar padding so OpenSSL can finish writing its stream.
        while stream.read(1024 * 1024):
            pass
    if inventory(dest) != meta:
        raise ValueError("restored file hashes differ from the sealed manifest")


def seal(root, key_path):
    data = root / "data"
    raw, enc, receipt = data / "raw", data / ".sealed.enc", data / ".sealed_manifest.json"
    if receipt.exists():
        key = get_key(root, key_path, False)
        manifest = read_json(receipt)
        meta = dict(manifest)
        signature = meta.pop("hmac_sha256", "")
        if not hmac.compare_digest(authenticate(enc, meta, key), signature):
            raise ValueError("sealed archive or manifest authentication failed")
        # This receipt was published after the original restore-and-hash check.
        # Retrying seal must never expose an existing archive before the lock.
        if raw.exists():
            if inventory(raw) != meta:
                raise ValueError("existing seal differs from raw data")
            shutil.rmtree(raw)
        return
    meta = inventory(raw)
    key = get_key(root, key_path, True)
    with tempfile.TemporaryDirectory(dir=data) as tmp:
        encrypted = Path(tmp) / "sealed"
        with cipher(encrypted, key) as stream, tarfile.open(fileobj=stream, mode="w|", dereference=True) as archive:
            for name in meta["directories"] + list(meta["files"]):
                archive.add(raw / name, arcname=name, recursive=False)
        manifest = {**meta, "hmac_sha256": authenticate(encrypted, meta, key)}
        restore(encrypted, manifest, key, Path(tmp) / "verified")
        if inventory(raw) != meta:
            raise ValueError("raw files changed during sealing")
        os.replace(encrypted, enc)
        save_json(receipt, manifest)
        shutil.rmtree(raw)


def unseal(root, key_path):
    verify_tier1_lock(root)
    data = root / "data"
    raw = data / "raw"
    key = get_key(root, key_path, False)
    manifest = read_json(data / ".sealed_manifest.json")
    with tempfile.TemporaryDirectory(dir=data) as tmp:
        staged = Path(tmp) / "raw"
        restore(data / ".sealed.enc", manifest, key, staged)
        if raw.exists():
            if inventory(raw) != inventory(staged):
                raise ValueError("refusing to overwrite differing raw data")
        else:
            staged.rename(raw)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="action", required=True)
    for name in ("seal", "unseal"):
        command = sub.add_parser(name)
        command.add_argument("--study", required=True, type=Path)
        command.add_argument("--key", type=Path, help="External 0600 password file")
        if name == "seal":
            command.add_argument("--verify", action="store_true", help="Verify before deletion (always enforced)")
    args = parser.parse_args()
    root = args.study.resolve()
    key = args.key or Path.home() / ".cache/ai-repro-keys" / (root.name + ".key")
    try:
        with study_lock(root):
            (seal if args.action == "seal" else unseal)(root, key)
    except (OSError, ValueError, KeyError, tarfile.TarError) as exc:
        parser.exit(1, f"{args.action} failed: {exc}\n")
    print(f"{args.action} verified for {root.name}")


if __name__ == "__main__":
    main()
