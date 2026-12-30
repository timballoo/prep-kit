#!/usr/bin/env python3
"""pre-commit adapter for gitleaks.

On a normal commit there are staged changes, so scan only the staged diff
(the index). In CI or `pre-commit run --all-files` nothing is staged, so scan
the committed tree (HEAD) exported to a temporary directory. Exporting HEAD
avoids flagging local-only, gitignored files such as .env or private/.
"""

import io
import os
import subprocess
import sys
import tarfile
import tempfile

CONFIG = ".gitleaks.toml"


def has_staged_changes() -> bool:
    result = subprocess.run(
        ["git", "diff", "--cached", "--quiet"],
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    return result.returncode != 0


def run_gitleaks(target: str, config: list[str]) -> int:
    command = [
        "gitleaks", "dir", target,
        "--redact", "--no-banner", *config,
    ]
    return subprocess.call(command)


def scan_head(config: list[str]) -> int:
    archive = subprocess.run(
        ["git", "archive", "--format=tar", "HEAD"],
        capture_output=True,
    )
    if archive.returncode != 0:
        # No commits yet (or not a git checkout): fall back to the tree.
        return run_gitleaks(".", config)
    with tempfile.TemporaryDirectory(prefix="gitleaks-head-") as tmp:
        with tarfile.open(fileobj=io.BytesIO(archive.stdout)) as tar:
            try:
                tar.extractall(tmp, filter="data")
            except TypeError:  # Python < 3.12
                tar.extractall(tmp)
        return run_gitleaks(tmp, config)


def main() -> int:
    config = ["--config", os.path.abspath(CONFIG)] if os.path.exists(CONFIG) else []
    if has_staged_changes():
        command = [
            "gitleaks", "git", "--pre-commit", "--staged",
            "--redact", "--no-banner", *config,
        ]
        return subprocess.call(command)
    return scan_head(config)


if __name__ == "__main__":
    sys.exit(main())
