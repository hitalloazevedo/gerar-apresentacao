#!/bin/bash
# Extrai um quadro a cada N segundos de um vídeo e monta folhas de contato, para:
#   - escolher os cortes de uma gravação longa (onde cada coisa acontece, o que precisa ser cortado);
#   - conferir o vídeo final (enquadramento, destaques, dados pessoais que vazaram).
#
# Uso: quadros.sh <video> <pasta-saida> [intervalo_s=2] [largura=480]
# Saída: q_0001.png, ... (um por instante), indice.txt (arquivo -> segundo) e folha_01.png, ...
#        (grades de 6x5; a célula k da folha f corresponde ao quadro (f-1)*30 + k do índice).
set -euo pipefail
[ $# -ge 2 ] || { echo "uso: $0 <video> <pasta> [intervalo_s] [largura]" >&2; exit 2; }
V=$1; D=$2; STEP=${3:-2}; WIDTH=${4:-480}
mkdir -p "$D"; rm -f "$D"/q_*.png "$D"/folha_*.png
DUR=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$V")
: > "$D/indice.txt"
i=0; t=0
while (( $(echo "$t < $DUR" | bc) )); do
  i=$((i + 1)); f=$(printf "q_%04d.png" "$i")
  ffmpeg -hide_banner -v error -y -ss "$t" -i "$V" -frames:v 1 -vf "scale=$WIDTH:-2" "$D/$f"
  printf "%s  %ss\n" "$f" "$t" >> "$D/indice.txt"
  t=$(echo "$t + $STEP" | bc)
done
ffmpeg -hide_banner -v error -y -i "$D/q_%04d.png" -vf "scale=320:-2,tile=6x5:padding=4:margin=4" "$D/folha_%02d.png"
echo "$i quadros em $D (índice em indice.txt)"
