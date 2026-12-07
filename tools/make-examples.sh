#!/bin/sh
# Makes the Error Level Analysis examples on this page with the installed
# forensics:error-level operation (defaults: quality 90, scale 20) and the
# gegl command line, from the repository's samples (samples/fetch-samples.py
# downloads them; credits in samples/README.md).
#   tools/make-examples.sh <gimp-forensics checkout> <scratch folder>
set -e
src=${1:?gimp-forensics checkout}/samples/images
tmp=${2:?scratch folder}
img=$(CDPATH='' cd -- "$(dirname "$0")/.." && pwd)/img
mkdir -p "$tmp" "$img"
for f in pin-concealed sogndal-composite lincoln-calhoun-composite; do
  gegl "$src/$f.jpg" -o "$tmp/$f-ela.png" -- forensics:error-level
  python3 -I -c "
import sys
from PIL import Image
a = Image.open(sys.argv[1]).convert('RGB'); b = Image.open(sys.argv[2]).convert('RGB')
w = 640; h = round(a.height * w / a.width)
a = a.resize((w, h), Image.LANCZOS); b = b.resize((w, h), Image.LANCZOS)
s = Image.new('RGB', (2 * w + 8, h), 'white'); s.paste(a, (0, 0)); s.paste(b, (w + 8, 0))
s.save(sys.argv[3], quality=88)
" "$src/$f.jpg" "$tmp/$f-ela.png" "$img/ela-$f.jpg"
done
