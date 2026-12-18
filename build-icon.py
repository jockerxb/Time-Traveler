"""Package PNG artwork into native macOS ICNS, retaining the original artwork."""
from pathlib import Path
import struct
import subprocess
import plistlib

root = Path(__file__).resolve().parent
iconset = (root / ".build/AppIcon.iconset").resolve()
iconset.mkdir(parents=True, exist_ok=True)
build = iconset.parent
normalizer_source = root / "Scripts/normalize-icon.swift"
normalizer = build / "normalize-icon"
if not normalizer.exists() or normalizer.stat().st_mtime < normalizer_source.stat().st_mtime:
    subprocess.run(["/usr/bin/xcrun", "swiftc", "-O", "-module-cache-path", str(build / "module-cache"), str(normalizer_source), "-o", str(normalizer)], check=True)
source = root / "Assets/AppIcon.png"
small_source = root / "Assets/AppIcon-Small.png"
normalized = build / "time-traveler-macos-standard.png"
subprocess.run([str(normalizer), "normalize", str(source), str(normalized)], check=True)
chunks = []
representations = {}
for code, size in (("icp4", 16), ("icp5", 32), ("icp6", 64), ("ic07", 128), ("ic08", 256), ("ic09", 512), ("ic10", 1024), ("ic11", 32), ("ic12", 64), ("ic13", 256), ("ic14", 512)):
    target = iconset / f"{code}.png"
    # City labels become illegible at Dock and Finder thumbnail sizes.
    artwork = small_source if size <= 256 else source
    subprocess.run([str(normalizer), "resize", str(artwork), str(target), str(size)], check=True, capture_output=True)
    png = target.read_bytes()
    chunks.append(code.encode("ascii") + struct.pack(">I", len(png) + 8) + png)
    representations[size] = png
body = b"".join(chunks)
icon_name = plistlib.loads((root / "Info.plist").read_bytes())["CFBundleIconFile"]
if not icon_name.endswith(".icns"):
    icon_name += ".icns"
(build / icon_name).write_bytes(b"icns" + struct.pack(">I", len(body) + 8) + body)
print(f"已生成原生 {icon_name}")

if __name__ == "__main__":
    import argparse
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--update-windows", action="store_true", help="also regenerate the checked-in Windows ICO")
    if parser.parse_args().update_windows:
        windows_sizes = (16, 32, 64, 128, 256)
        entries = []
        images = []
        offset = 6 + 16 * len(windows_sizes)
        for size in windows_sizes:
            data = representations[size]
            dimension = size % 256  # ICO encodes 256 pixels as zero.
            entries.append(struct.pack("<BBBBHHII", dimension, dimension, 0, 0, 1, 32, len(data), offset))
            images.append(data)
            offset += len(data)
        windows_icon = root / "Windows/TimeTraveler.Windows/Assets/AppIcon.ico"
        windows_icon.write_bytes(struct.pack("<HHH", 0, 1, len(entries)) + b"".join(entries + images))
        print(f"已更新 {windows_icon.relative_to(root)}")
