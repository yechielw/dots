"""Plan bounded Cachix jobs without realizing the NixOS system."""

import json
import re
import subprocess
import sys

SYSTEM = ".#nixosConfigurations.lenovo-thinkpad-x13.config.system.build.toplevel"


def missing(log):
    # Nix 2.35 --json lists the requested results, not the dependency plan.
    # Check the count so a truncated build list cannot silently drop packages.
    header = re.search(r"^(?:this derivation|these (\d+) derivations) will be built:$", log, re.M)
    paths = re.findall(r"^  (/nix/store/[^/\s]+\.drv)$", log, re.M)
    expected = int(header[1] or 1) if header else 0
    if len(paths) != expected:
        raise ValueError(f"Expected {expected} derivations, found {len(paths)}")
    return paths


def packages(paths):
    for start in range(0, len(paths), 64):
        data = json.loads(subprocess.check_output(
            ["nix", "derivation", "show", *paths[start:start + 64]]
        ))
        for name, drv in data["derivations"].items():
            env = drv["env"]
            # Skip system assembly, local helpers and non-substitutable outputs.
            if not env.get("pname") or env.get("preferLocalBuild") == "1":
                continue
            if env.get("allowSubstitutes", "1") != "1" or drv["system"] != "x86_64-linux":
                continue
            yield "/nix/store/" + name, drv


def batches(drvs):
    # Keep directly related builds together where possible. Never turn a
    # shared dependency into one unbounded job for the entire system.
    groups = [[] for _ in range(min(8, len(drvs)))]
    owners = {}
    limit = (len(drvs) + 7) // 8
    for path, drv in drvs:
        related = [owners[d] for d in drv["inputs"]["drvs"] if d in owners]
        available = [i for i, group in enumerate(groups) if len(group) < limit]
        i = min(available, key=lambda i: (-related.count(i), len(groups[i])))
        owners[path.split("/")[-1]] = i
        groups[i].append(path + "^*")
    return [{"id": i, "targets": group} for i, group in enumerate(groups, 1) if group]


if __name__ == "__main__":
    result = subprocess.run(
        ["nix", "build", "--dry-run", "--no-write-lock-file", "--log-format", "raw", SYSTEM],
        stderr=subprocess.PIPE, text=True,
    )
    print(result.stderr, file=sys.stderr)
    result.check_returncode()
    targets = list(packages(missing(result.stderr)))
    print(f"Selected {len(targets)} uncached packages", file=sys.stderr)
    print("batches=" + json.dumps(batches(targets), separators=(",", ":")))
