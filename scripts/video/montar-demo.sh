#!/bin/bash
# Monta uma demo curta (30–40 s) a partir de uma gravação de tela, com cartelas, legendas e destaques.
#
# Uso: montar-demo.sh <cenas.sh>
#
# <cenas.sh> é um arquivo bash (ver exemplo-cenas.sh) que define FONTE, CARTELAS e SAIDA
# e chama, na ordem do vídeo:
#   cartela <png> <duração_s>
#   cena <início_s> <duração_na_fonte_s> <velocidade> <crop w:h:x:y> <legenda.png> "<filtros extras>" <congelar_s>
#   destaque x y w h a_partir_de_s     -> devolve um drawbox para usar em "<filtros extras>"
#
# Coordenadas do crop: pixels da gravação original. Coordenadas do destaque: pixels da cena já
# redimensionada para TELA_W x TELA_H (padrão 1600x900). O áudio original nunca entra (-an).
# Requer ffmpeg/ffprobe e bc. Não usa drawtext: legendas vêm prontas das imagens de cartelas.swift.
set -euo pipefail

[ $# -eq 1 ] || { echo "uso: $0 <cenas.sh>" >&2; exit 2; }

# Padrões (o arquivo de cenas pode sobrescrever qualquer um)
FUNDO=0x0F1535        # cor das transições (use a cor de fundo das cartelas)
DESTAQUE=0xF2552C     # cor das caixas de destaque
TELA_X=160; TELA_Y=40; TELA_W=1600; TELA_H=900   # onde a tela do app entra sobre a imagem de legenda
FPS=30; CRF=18
FADE_CENA=0.25; FADE_CARTELA=0.35; ESPESSURA=7

N=0
PARTES=""

enc() { echo "-c:v libx264 -preset medium -crf $CRF -pix_fmt yuv420p -r $FPS -an -movflags +faststart"; }
prox() { printf "%s/%02d.mp4" "$PARTES" "$N"; }   # chame depois de N=$((N + 1)), fora de subshell

destaque() { echo "drawbox=x=$1:y=$2:w=$3:h=$4:color=$DESTAQUE:t=$ESPESSURA:enable='gte(t,$5)'"; }

cartela() {
  local png=$1 dur=$2 out; N=$((N + 1)); out=$(prox)
  ffmpeg -hide_banner -v error -y -loop 1 -t "$dur" -i "$CARTELAS/$png" \
    -vf "fps=$FPS,format=yuv420p,fade=t=in:st=0:d=$FADE_CARTELA:color=$FUNDO,fade=t=out:st=$(echo "$dur-$FADE_CARTELA" | bc):d=$FADE_CARTELA:color=$FUNDO" \
    -t "$dur" $(enc) "$out"
  echo "$(basename "$out")  cartela $png  ${dur}s"
}

cena() {
  local ss=$1 len=$2 sp=$3 crop=$4 cap=$5 extra=$6 hold=$7 out; N=$((N + 1)); out=$(prox)
  local dur; dur=$(echo "scale=3; $len/$sp + $hold" | bc)
  local fo; fo=$(echo "$dur-$FADE_CENA" | bc)
  local pad=""; [ "$hold" != "0" ] && pad=",tpad=stop_mode=clone:stop_duration=$hold"
  ffmpeg -hide_banner -v error -y -ss "$ss" -t "$len" -i "$FONTE" -loop 1 -t "$dur" -i "$CARTELAS/$cap" -filter_complex \
    "[0:v]crop=$crop,scale=$TELA_W:$TELA_H:flags=lanczos,setpts=(PTS-STARTPTS)/$sp,fps=$FPS$pad${extra:+,$extra},fade=t=in:st=0:d=$FADE_CENA:color=$FUNDO,fade=t=out:st=$fo:d=$FADE_CENA:color=$FUNDO[s];[1:v]fps=$FPS[bg];[bg][s]overlay=$TELA_X:$TELA_Y:shortest=1,format=yuv420p[v]" \
    -map "[v]" -t "$dur" $(enc) "$out"
  echo "$(basename "$out")  cena t=$ss  ${dur}s  ($cap)"
}

# Lê as variáveis primeiro, para criar a pasta de partes antes das chamadas.
FONTE=""; CARTELAS=""; SAIDA=""
eval "$(grep -E '^(FONTE|CARTELAS|SAIDA|FUNDO|DESTAQUE|TELA_[XYWH]|FPS|CRF)=' "$1")"
[ -f "$FONTE" ] || { echo "FONTE não encontrada: $FONTE" >&2; exit 1; }
[ -d "$CARTELAS" ] || { echo "pasta CARTELAS não encontrada: $CARTELAS" >&2; exit 1; }
[ -n "$SAIDA" ] || { echo "defina SAIDA" >&2; exit 1; }
PARTES="${SAIDA%.*}-partes"; mkdir -p "$PARTES"; rm -f "$PARTES"/*.mp4

source "$1"

ls "$PARTES"/*.mp4 | sed "s|^|file '|; s|$|'|" > "$PARTES/lista.txt"
ffmpeg -hide_banner -v error -y -f concat -safe 0 -i "$PARTES/lista.txt" -c copy -movflags +faststart "$SAIDA"

echo "---"
ffprobe -v error -show_entries format=duration:stream=codec_type,width,height -of compact "$SAIDA"
if ffprobe -v error -select_streams a -show_entries stream=index -of csv=p=0 "$SAIDA" | grep -q .; then
  echo "ATENÇÃO: o vídeo tem trilha de áudio" >&2
fi
