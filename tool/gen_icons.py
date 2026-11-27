#!/usr/bin/env python3
"""Regenerate app/lib/design_system/icon_paths.dart from the design export."""
import re, pathlib, shutil, subprocess
root = pathlib.Path(__file__).resolve().parent.parent
s = (root / 'design/screens/Icon.dc.html').read_text()
a = s.index('const P = {'); b = s.index('};', a)
items = re.findall(r"^\s*(\w+): '([^']+)'", s[a:b], re.M)
rename = {'int': 'intelligence'}
out = ["// GENERATED from design/screens/Icon.dc.html (the `P` map). Do not hand-edit paths.",
       "// Regenerate with: python3 tool/gen_icons.py",
       "// Icon set: 55 stroke icons on a 24 grid, round caps and joins.", "",
       "/// Icon ids, in the same order as the design canvas.", "enum ReIconId {"]
for i, (k, v) in enumerate(items):
    out.append(f"  {rename.get(k, k)}('{k}', '{v}'){',' if i < len(items) - 1 else ';'}")
out += ["", "  const ReIconId(this.id, this.pathData);", "",
        "  /// Id used on the design canvas (e.g. `int` for [intelligence]).", "  final String id;", "",
        "  /// SVG path data on a 24×24 grid.", "  final String pathData;", "",
        "  static ReIconId? byId(String id) {", "    for (final i in values) {",
        "      if (i.id == id) return i;", "    }", "    return null;", "  }", "",
        "  /// The six attribute icons (highlighted in the component library).",
        "  bool get isAttribute => const {str, agi, vit, intelligence, dex, wil}.contains(this);", "}", ""]
(root / 'app/lib/design_system/icon_paths.dart').write_text("\n".join(out))
# Keep the committed file in `dart format` shape so CI's format check stays green.
if shutil.which('dart'):
    subprocess.run(['dart', 'format', str(root / 'app/lib/design_system/icon_paths.dart')], check=True,
                   stdout=subprocess.DEVNULL)
print(len(items), 'icons')
