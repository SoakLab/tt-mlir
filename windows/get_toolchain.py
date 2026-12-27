# SPDX-FileCopyrightText: (c) 2026 Luxlith
#
# SPDX-License-Identifier: Apache-2.0
"""Gets the sources that tt-mlir is built with, and applies tt-mlir's patches to them.

  python windows/get_toolchain.py <toolchain folder> [--from <folder>]

They go into <toolchain folder>/src. The commits are the ones that env/CMakeLists.txt names, so they are written down in one
place only. With --from, unpatched checkouts of the same commits are copied from <folder>/<name> instead of being fetched.
"""
import argparse
import pathlib
import re
import shutil
import subprocess
import sys

REPO = pathlib.Path(__file__).resolve().parents[1]
# folder in src: (name of the version, repository, folders that are needed, patches in the order that env/CMakeLists.txt has)
SOURCES = {
    "llvm-project": (
        "LLVM_PROJECT",
        "https://github.com/llvm/llvm-project.git",
        ["llvm", "mlir", "cmake", "third-party", "libc"],
        ["affine-allow-symbol-vars"],
    ),
    "stablehlo": ("STABLEHLO", "https://github.com/openxla/stablehlo.git", [], ["stablehlo-complex-mul-expander"]),
    "shardy": ("SHARDY", "https://github.com/openxla/shardy.git", [], ["shardy", "shardy_mpmd_pybinds"]),
    "flatbuffers": ("FLATBUFFERS", "https://github.com/google/flatbuffers.git", [], []),
}


def git(folder, *args):
    return subprocess.run(["git", *args], cwd=folder, check=True, capture_output=True, text=True).stdout.strip()


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("toolchain", type=pathlib.Path)
    parser.add_argument("--from", dest="local", type=pathlib.Path)
    args = parser.parse_args()
    versions = dict(re.findall(r'set\((\w+)_VERSION "([0-9a-f]{40})"\)', (REPO / "env/CMakeLists.txt").read_text()))
    for name, (version, url, folders, patches) in SOURCES.items():
        commit, target = versions[version], args.toolchain.resolve() / "src" / name
        done = target / ".patched"  # Written last, so that a copy that was interrupted is noticed.
        if done.exists():
            if done.read_text() != commit:
                sys.exit(f"{target} is of another commit. Remove it to get {commit}.")
            print(f"{name}: is there already")
            continue
        if target.exists():
            sys.exit(f"{target} is not complete. Remove it and start again.")
        if args.local:
            origin = args.local.resolve() / name
            if git(origin, "rev-parse", "HEAD") != commit or git(origin, "status", "--porcelain"):
                sys.exit(f"{origin} is not an unchanged checkout of {commit}")
            shutil.copytree(origin, target, ignore=lambda d, names: {".git"} & set(names))
        else:
            target.mkdir(parents=True)
            git(target, "init", "-q")
            git(target, "config", "core.autocrlf", "false")
            git(target, "config", "core.longpaths", "true")
            git(target, "remote", "add", "origin", url)
            if folders:
                git(target, "sparse-checkout", "set", *folders)
            git(target, "fetch", "-q", "--depth", "1", "--filter=blob:none", "origin", commit)
            git(target, "checkout", "-q", "FETCH_HEAD")
        for patch in patches:
            git(target, "apply", "--whitespace=nowarn", str(REPO / f"env/patches/{patch}.patch"))
        done.write_text(commit)
        print(f"{name}: {commit[:10]}, {len(patches)} patches")


if __name__ == "__main__":
    main()
