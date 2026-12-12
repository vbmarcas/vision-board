#!/bin/bash
# Prepara o Mac para instalar o Lumea no iPhone (decisão 40). Guia: App/INSTALAR_NO_IPHONE.md.
# Rodar no Terminal, de dentro da pasta do projeto:
#     bash App/scripts/preparar_mac.sh
# O que faz: confere o Xcode e o XcodeGen, cria o arquivo local da equipe (fora do git),
# monta o projeto e abre no Xcode. Não instala nada sozinho e não manda nada para a internet.
set -euo pipefail

cd "$(dirname "$0")/.."   # pasta App/

parar() {
    echo
    echo "$1"
    echo
    exit 1
}

# 1. Xcode
if ! xcodebuild -version >/dev/null 2>&1; then
    if [ -d /Applications/Xcode.app ]; then
        parar "O Xcode está instalado, mas o Terminal não está usando ele. Rode este comando (ele pede a senha do Mac):
    sudo xcode-select -s /Applications/Xcode.app
Depois abra o Xcode uma vez, aceite os termos e rode este script de novo."
    fi
    parar "Falta o Xcode. Instale pela App Store do Mac (é grátis), abra uma vez e aceite os termos.
Depois rode este script de novo."
fi
echo "Xcode: $(xcodebuild -version | head -1)"

# 2. XcodeGen (monta o projeto do Xcode a partir do project.yml)
if ! command -v xcodegen >/dev/null 2>&1; then
    if command -v brew >/dev/null 2>&1; then
        parar "Falta o XcodeGen. Rode este comando no Terminal e depois rode este script de novo:
    brew install xcodegen"
    fi
    parar "Falta o XcodeGen, e para instalar ele é preciso o Homebrew.
1. Instale o Homebrew pelo site https://brew.sh (copie o comando da página e cole no Terminal).
2. Depois rode:  brew install xcodegen
3. Rode este script de novo."
fi
echo "XcodeGen: $(xcodegen --version 2>/dev/null | head -1)"

# 3. Arquivo local da equipe (não vai para o git)
LOCAL="Config/Equipe.xcconfig.local"
if [ ! -f "$LOCAL" ]; then
    cp Config/Equipe.xcconfig.exemplo "$LOCAL"
    echo "Criei $LOCAL a partir do modelo."
fi
if ! grep -Eq '^DEVELOPMENT_TEAM *= *[A-Z0-9]{10} *$' "$LOCAL"; then
    echo
    echo "Falta o código da equipe (Team ID) da sua conta de desenvolvedor da Apple."
    echo "Onde achar: developer.apple.com > Conta (Account) > Detalhes da assinatura (Membership details)."
    echo "São 10 letras e números, como ABCDE12345."
    printf "Código da equipe: "
    read -r TEAM
    TEAM=$(printf '%s' "$TEAM" | tr -d '[:space:]' | tr '[:lower:]' '[:upper:]')
    if ! printf '%s' "$TEAM" | grep -Eq '^[A-Z0-9]{10}$'; then
        parar "Esse código não tem 10 letras e números. Confira no site e rode este script de novo."
    fi
    sed "s/^DEVELOPMENT_TEAM *=.*/DEVELOPMENT_TEAM = $TEAM/" "$LOCAL" > "$LOCAL.tmp"
    mv "$LOCAL.tmp" "$LOCAL"
    echo "Guardei o código da equipe em $LOCAL."
fi

# 4. Montar o projeto e abrir no Xcode
xcodegen generate
echo
echo "Pronto. No Xcode, escolha o esquema \"Lumea no iPhone\", escolha o iPhone da Vanessa e aperte o ▶ (Run)."
open Lumea.xcodeproj
