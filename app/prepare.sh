#!/usr/bin/env bash
# Builds app/www: the game with every library, model, texture and font bundled, so the app runs offline.
set -euo pipefail
cd "$(dirname "$0")"
rm -rf www && mkdir -p www/lib/three www/lib/fonts
cp ../index.html ../merkava_mk4.glb www/ && cp -r ../env www/
T=node_modules/three
cp $T/build/three.min.js www/lib/three/
cp -r $T/examples/js www/lib/three/js
cp -r node_modules/@fontsource/heebo www/lib/fonts/heebo
cp -r node_modules/@fontsource/karantina www/lib/fonts/karantina
python3 - <<'PY'
import re
p='www/index.html';s=open(p,encoding='utf-8').read()
s=s.replace('https://cdn.jsdelivr.net/npm/three@0.128.0/build/three.min.js','lib/three/three.min.js')
s=s.replace('https://cdn.jsdelivr.net/npm/three@0.128.0/examples/js/','lib/three/js/')
fonts=''.join(f'<link rel="stylesheet" href="lib/fonts/{f}.css">' for f in ['heebo/300','heebo/400','heebo/600','heebo/800','karantina/400','karantina/700'])
s,n=re.subn(r'<link[^>]*fonts\.googleapis\.com[^>]*>',fonts,s);assert n==1,n
s=re.sub(r'<link[^>]*fonts\.gstatic\.com[^>]*>','',s)
left=re.findall(r'https://cdn\.jsdelivr[^"\']*',s);assert not left,left
open(p,'w',encoding='utf-8').write(s)
PY
echo "www ready: $(du -sh www | cut -f1)"
