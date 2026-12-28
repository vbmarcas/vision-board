#!/bin/bash
# Compila uma vez e roda todos os testes do Core em 3 partes ao mesmo tempo. Toda classe de teste cai em exatamente uma parte;
# as mais demoradas da rodada anterior são repartidas primeiro (tempos em .tmp/testes/tempos.txt).
cd "$(dirname "$0")/../Core" || exit 1
T=../.tmp/testes; mkdir -p "$T"
SW(){ powershell -NoProfile -ExecutionPolicy Bypass -File '..\ferramentas\swift.ps1' "$@"; }
SW build --build-tests --scratch-path ../.tmp/build-gerente > "$T/build.log" 2>&1 || { grep -a "error:" "$T/build.log" | cut -c1-260 | head; echo "NAO COMPILOU"; exit 1; }
grep -ho "class [A-Za-z0-9_]*: XCTestCase" Tests/LumeaCoreTests/*.swift | sed 's/class //;s/: XCTestCase//' | sort -u > "$T/classes.txt"
touch "$T/tempos.txt"
awk 'NR==FNR{s[$1]=$2;next}{print (($1 in s)?s[$1]:1), $1}' "$T/tempos.txt" "$T/classes.txt" | sort -rn |
  awk -v t="$T" '{m=0;for(p=1;p<3;p++)if(c[p]+0<c[m]+0)m=p;c[m]+=$1;l[m]=l[m](l[m]?"|":"")"\\."$2"/"}END{for(p=0;p<3;p++)print l[p]>(t"/parte" p ".txt")}'
rm -f "$T"/t[012].log
for p in 0 1 2; do SW test --skip-build --scratch-path ../.tmp/build-gerente --filter "$(cat "$T/parte$p.txt")" > "$T/t$p.log" 2>&1 & done
wait
for p in 0 1 2; do grep -a "Executed" "$T/t$p.log" | tail -1; done
grep -a "error:" "$T"/t[012].log | cut -c1-260 | head -20
cat "$T"/t[012].log | grep -aA1 "Test Suite '[A-Za-z0-9_]*Tests' \(passed\|failed\)" | tr -d '\r' |
  awk -F"'" '/Test Suite/{n=$2} /Executed/{match($0,/in [0-9.]+/);print n, substr($0,RSTART+3,RLENGTH-3)}' | sort -u > "$T/tempos.novo"
RODARAM=$(wc -l < "$T/tempos.novo"); CLASSES=$(wc -l < "$T/classes.txt")
[ "$RODARAM" -eq "$CLASSES" ] && mv "$T/tempos.novo" "$T/tempos.txt"
echo "classes: $CLASSES · rodaram: $RODARAM"
[ "$RODARAM" -eq "$CLASSES" ] && ! grep -aq "error:" "$T"/t[012].log
