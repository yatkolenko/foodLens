#!/usr/bin/env python3
"""Validate translations and run the Foundation-only localization regressions on macOS."""

import json
import os
from pathlib import Path
import plistlib
import re
import shutil
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[1]
APP = ROOT / "FoodLens"
ENTRY = re.compile(r'^\s*("(?:\\.|[^"\\])*")\s*=\s*("(?:\\.|[^"\\])*");\s*$')
FORMAT = re.compile(r'%(?:\d+\$)?[-+ #0]*(?:\d+)?(?:\.\d+)?(?:hh|ll|[hlLqztj])?[@diuoxXfFeEgGcCsSpaA%]')


def read_strings(path):
    result = {}
    for line in path.read_text().splitlines():
        if not line.strip() or line.lstrip().startswith("/*"):
            continue
        match = ENTRY.fullmatch(line)
        assert match, f"Invalid strings entry in {path}: {line[:100]}"
        key, value = map(json.loads, match.groups())
        assert key not in result, f"Duplicate translation key in {path}: {key}"
        assert value, f"Empty translation in {path}: {key}"
        result[key] = value
    return result


def main():
    russian = read_strings(APP / "ru.lproj/Localizable.strings")
    english = read_strings(APP / "en.lproj/Localizable.strings")
    assert russian.keys() == english.keys(), "Russian and English translation keys differ"
    for key in russian:
        assert FORMAT.findall(russian[key]) == FORMAT.findall(english[key]), f"Format placeholders differ: {key}"
    used = set()
    for source in APP.rglob("*.swift"):
        for match in re.finditer(r'L10n\.(?:string|errorString)\(\s*("(?:\\.|[^"\\])*")', source.read_text()):
            used.add(json.loads(match[1]))
    assert used <= russian.keys(), f"Missing translations: {used - russian.keys()}"
    for language in ("ru", "en"):
        permissions = read_strings(APP / f"{language}.lproj/InfoPlist.strings")
        assert set(permissions) == {
            "NSCameraUsageDescription", "NSMicrophoneUsageDescription",
            "NSPhotoLibraryUsageDescription", "NSSpeechRecognitionUsageDescription",
        }
    print(f"Translation coverage and format checks passed ({len(russian)} keys per language).", flush=True)

    sources = [
        "Utilities/Localization.swift", "Utilities/Calendar+DayKey.swift", "Utilities/Date+StartOfDay.swift",
        "Models/UserProfile.swift", "Models/MealType.swift", "Models/FoodEntry.swift",
        "Models/WeightLogEntry.swift", "Models/DailyNutritionAdvice.swift",
        "Services/GoalsCalculator.swift", "Services/LegacyImportService.swift",
    ]
    env = dict(os.environ)
    if "DEVELOPER_DIR" not in env and Path("/Applications/Xcode.app/Contents/Developer").exists():
        env["DEVELOPER_DIR"] = "/Applications/Xcode.app/Contents/Developer"
    with tempfile.TemporaryDirectory(prefix="foodlens-localization-") as directory:
        bundle = Path(directory) / "LocalizationChecks.app/Contents"
        executable = bundle / "MacOS/LocalizationChecks"
        executable.parent.mkdir(parents=True)
        resources = bundle / "Resources"
        resources.mkdir()
        for language in ("ru", "en"):
            shutil.copytree(APP / f"{language}.lproj", resources / f"{language}.lproj")
        with (bundle / "Info.plist").open("wb") as file:
            plistlib.dump({"CFBundleIdentifier": "dev.foodlens.localization-checks", "CFBundleExecutable": "LocalizationChecks"}, file)
        subprocess.run([
            "xcrun", "swiftc", "-swift-version", "5", "-default-isolation", "MainActor",
            *[str(APP / source) for source in sources],
            str(ROOT / "Tests/LocalizationChecks.swift"), "-o", str(executable),
        ], check=True, env=env)
        subprocess.run([str(executable)], check=True, env=env)


if __name__ == "__main__":
    main()
