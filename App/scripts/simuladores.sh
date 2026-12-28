#!/bin/bash
# Escolhe os dois iPhones das fotos, no iOS mais novo instalado:
#  - um de 6,1" (iPhone 16, 15, 16e ou 14); num Xcode mais novo, sem eles, o primeiro iPhone que houver;
#  - um pequeno (iPhone SE 3ª geração; se não existir, cria).
# Escreve SIM_GRANDE e SIM_PEQUENO (UDIDs) no $GITHUB_ENV, ou na saída se não houver.
set -euo pipefail

json=$(mktemp)
xcrun simctl list -j > "$json"

saida=$(python3 - "$json" <<'PY'
import json, sys, subprocess
d = json.load(open(sys.argv[1]))
runtimes = [r for r in d["runtimes"] if r.get("isAvailable") and r["identifier"].split(".")[-1].startswith("iOS-")]
def versao(r):
    return [int(x) for x in r["version"].split(".")]
runtimes.sort(key=versao, reverse=True)
grandes = ["iPhone 16", "iPhone 15", "iPhone 16e", "iPhone 14"]
pequenos = ["iPhone SE (3rd generation)"]
for r in runtimes:
    devs = [x for x in d["devices"].get(r["identifier"], []) if x.get("isAvailable")]
    nomes = {x["name"]: x["udid"] for x in devs}
    grande = next((nomes[n] for n in grandes if n in nomes), None)
    if not grande:
        grande = next((u for n, u in nomes.items() if n.startswith("iPhone") and "SE" not in n), None)
    if not grande:
        continue
    pequeno = next((nomes[n] for n in pequenos if n in nomes), None)
    if not pequeno:
        tipo = "com.apple.CoreSimulator.SimDeviceType.iPhone-SE-3rd-generation"
        try:
            pequeno = subprocess.check_output(["xcrun", "simctl", "create", "iPhone SE (3rd generation)", tipo, r["identifier"]], text=True).strip()
        except subprocess.CalledProcessError:
            pequeno = None
    print(f"SIM_RUNTIME={r['identifier']}")
    print(f"SIM_GRANDE={grande}")
    if pequeno:
        print(f"SIM_PEQUENO={pequeno}")
    break
PY
)
echo "$saida"
if [ -n "${GITHUB_ENV:-}" ]; then
  echo "$saida" >> "$GITHUB_ENV"
fi
