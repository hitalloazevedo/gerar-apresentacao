# Tabela de cenas de exemplo (demo de 34 s de um app web, gravação de 229 s em 3248x2122).
# Uso: montar-demo.sh exemplo-cenas.sh
# Cada cena conta UMA coisa, dita na legenda. Esperas viram aceleração; o fim de cada cena pode
# congelar alguns segundos para dar tempo de ler.

FONTE="/caminho/da/gravacao.mov"
CARTELAS="/caminho/da/pasta/das/cartelas"     # saída de cartelas.swift
SAIDA="/caminho/de/saida/demo.mp4"

#        início  dur. fonte  veloc.  crop (w:h:x:y)      legenda               destaques                           congelar
cartela cartela_inicio.png 2.5
cena     28.3    2.6         1       1440:810:960:240    leg_vaga.png          ""                                  0
cena     53.0    0.3         1       1440:810:960:380    leg_mascara.png       "$(destaque 105 595 300 290 0.5)"   3.2
cena     68.2    2.2         1       1440:810:960:224    leg_pergunta.png      ""                                  0
cena     70.4    17.8        5.5     1440:810:960:600    leg_resposta.png      ""                                  0.8
cena     123.0   2.2         1       1440:810:960:440    leg_requisitos.png    "$(destaque 125 540 1345 100 0.4)"  0
cena     127.5   60.5        17      1680:945:840:890    leg_conferencia.png   "$(destaque 215 505 1170 165 1.2)"  0.6
cena     189.0   4.0         1       1440:810:960:530    leg_resultado.png     "$(destaque 915 590 515 115 0.8)"   0
cena     220.0   5.5         1       1680:945:826:600    leg_pdf.png           "$(destaque 120 735 915 108 1.0)"   0
cartela cartela_fim.png 3.5
