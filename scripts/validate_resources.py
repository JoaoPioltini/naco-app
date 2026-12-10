#!/usr/bin/env python3
"""Validate portable asset names and report recorded narration coverage."""
import json
from pathlib import Path

root = Path(__file__).resolve().parents[1] / "chefe" / "chefe"
errors = []
for contents in (root / "Assets.xcassets").rglob("Contents.json"):
    names = {item.name for item in contents.parent.iterdir()}
    for image in json.loads(contents.read_text()).get("images", []):
        filename = image.get("filename")
        if filename and filename not in names:
            errors.append(f"Missing asset: {contents.parent.name}/{filename}")

recipes = json.loads((root / "jsonformatter.json").read_text())
fallbacks = []
for recipe in recipes:
    if not (root / "Assets.xcassets" / "Images" / f"{recipe['recipeImage']}.imageset").is_dir():
        errors.append(f"Missing recipe image set: {recipe['recipeImage']}")
    for step in recipe["steps"]:
        filename = f"{recipe['id']}_{step['order']}.m4a"
        if not (root / "Models" / "Audios" / filename).is_file():
            if not step["desc"].strip():
                errors.append(f"Neither recording nor readable fallback: {filename}")
            fallbacks.append(filename)

for error in errors:
    print(error)
print(f"Validated {len(recipes)} recipe image references; {len(fallbacks)} step(s) use synthesized narration fallback.")
if fallbacks:
    print("Synthesized fallback:", ", ".join(fallbacks))
raise SystemExit(bool(errors))
