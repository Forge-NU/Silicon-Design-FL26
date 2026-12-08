"""Project-local compatibility patch for rectangular SKY130 MIM cells, W >= L.

The original auxiliary EDGE layers crash Pegasus 25.13-s012. Compute the same
rectangle dimensions from area/perimeter, retain all W/L comparisons, and keep
individual capacitors so parallel reduction cannot discard their dimensions.
Validated using a matching 64-cap bank and deliberate W and L mismatch cases.
"""
from pathlib import Path
import re
import sys

source, destination, gds, top = sys.argv[1:]
s = Path(source).read_text()
s = re.sub(r'(?m)^layout_path\s+.*$', 'layout_path "' + gds + '"', s)
s = re.sub(r'(?m)^layout_primary\s+.*$', 'layout_primary ' + top, s)
old = 'device C (cap_mim_m3__base) capacitor top_plate (PLUS) bottom_plate (MINUS) < cap_width > < cap_length > -element "C" cmacro CAP_PROPERTIES capacitor cap_width cap_length'
new = 'device C (cap_mim_m3__base) capacitor top_plate (PLUS) bottom_plate (MINUS) -element "C" cmacro CAP_PROPERTIES capacitor'
assert s.count(old) == 1, 'Expected MIM recognition statement not found exactly once.'
s = s.replace(old, new)
macro = '''dmacro CAP_PROPERTIES dev_shape {
    [
    PROPERTY l, w
    a = area(dev_shape)
    p = perimeter(dev_shape)
    w = (p + sqrt(p*p - 16*a))/4
    l = a/w
    ]
}'''
s, count = re.subn(r'dmacro CAP_PROPERTIES[^\{]*\{.*?\n\}', macro, s, flags=re.S)
assert count == 1
s += '\nlvs_reduce no -parallel_caps;\nlvs_reduce no -series_caps;\n'
Path(destination).write_text(s)
