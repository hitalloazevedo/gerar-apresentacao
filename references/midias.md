# Mídias para o deck

## Sumário
- Dados pessoais: regras que valem para toda mídia
- Antes e depois a partir de PDFs
- QR code
- Capturas de tela
- Demo em vídeo (30–40 s)

Os scripts estão em `scripts/` e usam frameworks do macOS (PDFKit, CoreImage, AppKit). Em outro sistema, use os equivalentes: `pdftoppm` para PDF, `qrencode` para QR e Pillow para as cartelas. O fluxo é o mesmo.

---

## Dados pessoais

Estas regras valem antes de qualquer mídia sair do computador do usuário. Um upload para o deck é uma publicação.

- **PDF "mascarado" não é seguro.** A tarja pode estar só no desenho, com o texto original intacto na camada de texto (dá para selecionar e copiar). Use apenas a imagem rasterizada (`midia.swift pdf`) e nunca envie o PDF.
- **Confira o texto extraído.** Se `pdftotext` ou a seleção do PDF mostram nome, e-mail ou telefone, o PDF vaza dados.
- **Em vídeo, corte em vez de desfocar.** Desfoque leve pode ser revertido e chama atenção. Recorte o enquadramento para excluir o cabeçalho com o e-mail logado, a barra de favoritos e as linhas de contato.
- **Confira quadro a quadro.** Gere a folha de quadros do vídeo final (`quadros.sh <video> <pasta> 1`) e procure nome, e-mail, telefone e URLs pessoais. Diga ao usuário o que sobrou e por que ficou.
- **Consentimento.** Currículo, depoimento ou caso de cliente real só entra com consentimento; deixe isso na lista "a confirmar".
- **Afirmações nas mídias.** Se o "depois" traz algo que não estava no "antes" (um número, um idioma, um resultado), confirme de onde veio antes de usar como prova.

## Antes e depois a partir de PDFs

```bash
swift scripts/midia.swift pdf antes.pdf cv-antes.png 1600
swift scripts/midia.swift pdf depois.pdf cv-depois.png 1600
```

No slide:
- coloque as duas imagens lado a lado, na mesma altura;
- use de 3 a 4 chamadas curtas apontando o que mudou ("Resumo no lugar do objetivo genérico");
- o título deve dizer a conclusão.

Se o original tem várias páginas e o resultado uma, mostre isso, porque é um argumento.

## QR code

```bash
swift scripts/midia.swift qr "https://app.exemplo.com/?utm_source=pitch&utm_campaign=<evento>" qr.png 900 "#0F1535"
swift scripts/ler-qr.swift qr.png     # precisa imprimir exatamente a URL acima
```

- **UTM:** o parâmetro `utm_source` deixa medir quem chegou pela apresentação. Cite isso nas notas.
- **Cor:** use a cor escura da marca sobre branco. QR claro sobre fundo escuro falha em muitos leitores.
- **Quando mostrar:** no slide de fechamento, que fica na tela durante as perguntas.

## Capturas de tela

- Capture o app em produção, com dados de demonstração, nunca com a conta pessoal visível.
- Recorte a barra do navegador e qualquer área com dados da conta logada.
- No macOS, `sips -c <alt> <larg> --cropOffset <y> <x>` recorta. `ffmpeg -i in.png -vf crop=w:h:x:y out.png` também serve.

## Demo em vídeo (30–40 s)

Uma gravação de tela crua de 3 a 4 minutos não funciona em pitch. A versão editada conta uma história em 8 a 10 cenas, cada uma com uma única mensagem na legenda. O áudio original sai; a fala ao vivo ou as legendas contam a história.

### 1. Entender a gravação

```bash
ffprobe -v error -show_entries format=duration:stream=codec_type,width,height,r_frame_rate -of compact gravacao.mov
bash scripts/video/quadros.sh gravacao.mov quadros 2        # um quadro a cada 2 s, com indice.txt
```

Olhe as folhas de quadros e anote, para cada momento útil, o segundo e a região da tela que importa. Anote também onde aparecem dados pessoais, para cortar.

### 2. Escrever a história antes de cortar

Uma legenda por cena, de até cerca de 60 caracteres, que caiba em uma linha. Um arco que funciona para produto:

1. **Abertura:** cartela de 2 a 3 s com o logo e a promessa.
2. **Entrada:** o que o usuário fornece. Numere os passos (①②③) para casar com o slide de solução.
3. **O diferencial acontecendo:** a tela que só o seu produto tem.
4. **A interação principal,** com a espera acelerada.
5. **O processamento:** esperas longas a 10–20× de velocidade, com destaque na garantia ("nenhum número inventado").
6. **O resultado com número,** em destaque.
7. **O resultado final,** com destaque no que prova o diferencial.
8. **Fechamento:** cartela de 3 a 4 s com a frase e o link.

### 3. Gerar cartelas e legendas

Copie `scripts/video/exemplo-cartelas.json` e ajuste:

- **fontes:** arquivos .woff/.ttf da marca. O script lista os nomes PostScript registrados.
- **cores:** fundo, texto, destaque, suave.
- **logo:** SVG (macOS 14+) ou PNG.
- **textos.**

```bash
swift scripts/video/cartelas.swift cartelas.json cartelas/
```

O script recusa legenda longa demais. Encurte o texto em vez de diminuir a fonte.

### 4. Montar

Copie `scripts/video/exemplo-cenas.sh`, defina `FONTE`, `CARTELAS` e `SAIDA` e escreva uma linha por cena:

```
cena <início_s> <duração_na_fonte_s> <velocidade> <crop w:h:x:y> <legenda.png> "<destaques>" <congelar_s>
```

- **Crop:** em pixels da gravação, na proporção 16:9 (por exemplo 1440:810 ou 1680:945). Escolha a área que exclui cabeçalho, favoritos e dados pessoais.
- **Velocidade:** 1 para ações curtas, 4–6× para digitação, 10–20× para esperas.
- **Congelar:** segundos parados no último quadro, para dar tempo de ler o resultado.
- **Destaque:** `"$(destaque x y w h a_partir_de_s)"`, em pixels da cena já redimensionada (1600×900). Para achar a posição, extraia um quadro da parte gerada e meça.

```bash
bash scripts/video/montar-demo.sh cenas.sh
```

O script imprime a duração de cada parte e do total e avisa se sobrou trilha de áudio.

### 5. Conferir e ajustar

```bash
bash scripts/video/quadros.sh demo.mp4 conferencia 1
```

Olhe a folha de quadros e confira:

- a digitação termina antes do corte;
- o destaque está sobre o elemento certo;
- a legenda não cobre nada;
- não há dados pessoais.

Ajuste a tabela e rode de novo; cada rodada leva menos de um minuto.

### 6. Pôr no deck e entregar

- **No deck:** extraia um quadro representativo como imagem parada (`ffmpeg -ss 18 -i demo.mp4 -frames:v 1 still.png`), envie o vídeo e a imagem e use o vídeo no slide de demo.
- **Notas:** diga que as esperas foram aceleradas e qual foi o tempo real, porque a plateia pergunta.
- **Cópia local:** salve o vídeo na Área de Trabalho ou na pasta do projeto, para apresentar sem depender da internet do evento.
