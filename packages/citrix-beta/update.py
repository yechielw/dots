import base64
import json
from pathlib import Path
import re
import stat
import sys
from tempfile import TemporaryDirectory
from urllib.request import urlopen

from bs4 import BeautifulSoup


ARCHIVE = re.compile(
    r"//downloads\.citrix\.com/[^/]+/linuxx64-([0-9]+(?:\.[0-9]+){3})\.tar\.gz\?.+"
)
SHA256 = re.compile(r"SHA-256\s*-\s*([0-9a-f]{64})", re.IGNORECASE)


def version_key(version):
    return tuple(map(int, version.split(".")))


def read_release(page):
    soup = BeautifulSoup(page, "html.parser", multi_valued_attributes=None)
    archives = {}
    for link in soup.select(".ctx-download-entry a.ctx-dl-link[rel]"):
        match = ARCHIVE.fullmatch(link["rel"])
        if match:
            archives.setdefault(match[1], []).append(link)

    if not archives:
        raise ValueError("No x86-64 Workspace tarball found on the Citrix preview page")

    version = max(archives, key=version_key)
    links = archives[version]
    if len(links) != 1:
        raise ValueError(f"Expected one x86-64 Workspace tarball for {version}")

    entry = links[0].find_parent(class_="ctx-download-entry")
    checksums = [
        match[1]
        for item in entry.select(".ctx-checksum-list > li")
        if (match := SHA256.fullmatch(item.get_text(" ", strip=True)))
    ]
    if len(checksums) != 1:
        raise ValueError(f"Expected one published SHA-256 for {version}")

    digest = base64.b64encode(bytes.fromhex(checksums[0])).decode("ascii")
    return {"version": version, "hash": f"sha256-{digest}"}


def update_pin(pin, release):
    current = json.loads(pin.read_text(encoding="utf-8"))
    if version_key(release["version"]) < version_key(current["version"]):
        raise ValueError(
            f'Citrix lists {release["version"]}, older than the pinned {current["version"]}'
        )
    if release == current:
        print(f'Citrix Workspace preview {current["version"]} is already up to date')
        return

    with TemporaryDirectory(dir=pin.parent) as directory:
        staged = Path(directory) / pin.name
        staged.write_text(json.dumps(release, indent=2) + "\n", encoding="utf-8")
        staged.chmod(stat.S_IMODE(pin.stat().st_mode))
        staged.replace(pin)

    print(f'Citrix Workspace preview {release["version"]} ({release["hash"]})')


def main():
    homepage, filename = sys.argv[1:]
    with urlopen(homepage, timeout=30) as response:
        release = read_release(response.read())
    update_pin(Path(filename), release)


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError) as error:
        sys.exit(f"Citrix beta update failed: {error}")
