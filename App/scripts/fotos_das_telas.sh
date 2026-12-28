#!/bin/bash
# Abre as telas da rodada atual no simulador e guarda uma foto de cada uma (LumeaUITests/TelasTests).
# Assim o Gerente olha as telas do Windows, sem pedir prints à Vanessa. Só usa dados de demonstração:
# não toca no iPhone nem no que está instalado nele. Rodar depois de preparar_mac.sh, na pasta do projeto:
#     bash App/scripts/fotos_das_telas.sh
# As fotos saem em telas/<dia e hora>/ (fora do git). O script não apaga nenhum arquivo.
# Para mandar ao Gerente, num ramo só delas:
#     git switch -c mac-fotos-10 && git add -f telas && git commit -m "Fotos das telas" && git push -u origin mac-fotos-10
set -euo pipefail

cd "$(dirname "$0")/.."   # pasta App/

SAIDA="$(cd .. && pwd)/telas/$(date +%Y-%m-%d-%H%M%S)"
MONTAGEM="${TMPDIR:-/tmp}/lumea-fotos-montagem"   # reaproveitada: da segunda vez é mais rápido
SE="iPhone SE (3rd generation)"

if [ ! -d Lumea.xcodeproj ]; then
    echo "Falta montar o projeto. Rode antes: bash App/scripts/preparar_mac.sh"
    exit 1
fi

# 1. Os simuladores: um iPhone comum e um pequeno, onde as telas apertam mais.
tinha_se=$(xcrun simctl list devices available | grep -cF "$SE" || true)
escolha=$(bash scripts/simuladores.sh)
grande=$(printf '%s\n' "$escolha" | sed -n 's/^SIM_GRANDE=//p')
pequeno=$(printf '%s\n' "$escolha" | sed -n 's/^SIM_PEQUENO=//p')
if [ -z "$grande" ]; then
    echo "Nenhum simulador de iPhone instalado. No Xcode, abra Settings > Components e baixe o iOS."
    exit 1
fi
destinos=(-destination "id=$grande")
if [ -n "$pequeno" ]; then destinos+=(-destination "id=$pequeno"); fi

# O simulador pequeno que o script criou sai no fim; o que já existia no Mac fica.
arrumar() {
    if [ "$tinha_se" = "0" ] && [ -n "$pequeno" ]; then
        xcrun simctl shutdown "$pequeno" >/dev/null 2>&1 || true
        xcrun simctl delete "$pequeno" >/dev/null 2>&1 || true
    fi
}
trap arrumar EXIT

# 2. Montar, abrir cada tela e fotografar.
TRABALHO=$(mktemp -d "${TMPDIR:-/tmp}/lumea-fotos.XXXXXX")
mkdir -p "$TRABALHO/fotos" "$SAIDA"
echo "Montando o app e abrindo as telas. Leva uns minutos."
TEST_RUNNER_TELAS_DIR="$TRABALHO/fotos" xcodebuild test \
    -project Lumea.xcodeproj -scheme Lumea -configuration Debug \
    "${destinos[@]}" -disable-concurrent-destination-testing \
    -only-testing:LumeaUITests/TelasTests \
    -derivedDataPath "$MONTAGEM" \
    -resultBundlePath "$TRABALHO/telas.xcresult" \
    CODE_SIGNING_ALLOWED=NO > "$TRABALHO/telas.log" 2>&1 || true

# 3. JPG menor, para o ramo ficar leve.
total=0
for foto in "$TRABALHO"/fotos/*.png; do
    [ -e "$foto" ] || continue
    nome=$(basename "$foto" .png)
    sips -s format jpeg -s formatOptions 75 -Z 1500 "$foto" --out "$SAIDA/$nome.jpg" >/dev/null
    total=$((total + 1))
done

echo "Fotos: $total, na pasta $SAIDA"
if grep -q "TEST SUCCEEDED" "$TRABALHO/telas.log"; then
    echo "Todas as telas abriram."
else
    echo "Algo falhou. O que o registro diz ($TRABALHO/telas.log):"
    grep -E "error:|Telas sem a marca|o app fechou|TEST FAILED|BUILD FAILED" "$TRABALHO/telas.log" | sort -u | head -20 || true
    [ "$total" -gt 0 ] || exit 1
fi
