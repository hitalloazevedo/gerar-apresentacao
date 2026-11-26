---
name: gerar-apresentacao
description: Cria apresentações completas a partir do material do projeto (documentos, planilhas, pesquisas, código): roteiro falado com tempos, deck na identidade visual da marca, notas do apresentador, apêndice para perguntas, mídias prontas (antes e depois, QR code, demo em vídeo editada) e a lista do que falta confirmar. Use sempre que o usuário pedir deck, slides, apresentação, pitch, demo day, banca, apresentação para investidores, diretoria, cliente, time ou turma ("faz os slides", "monta uma apresentação", "preciso apresentar X em N minutos", "make a pitch deck"), mesmo sem citar formato, e também quando pedir só o roteiro de um pitch ou um vídeo de demo para apresentar. Não use para editar um .pptx que já existe (isso é da skill pptx).
---

# Gerar apresentação

Uma apresentação é um argumento falado; os slides servem ao roteiro, não o contrário. Três ideias sustentam o processo inteiro:

1. **Nenhum número sem fonte.** A plateia (banca, investidor, diretoria) pergunta "de onde veio isso?". Um dado inventado ou arredondado para impressionar destrói a credibilidade do resto. O que não tem fonte vira lacuna visível, como `[__]`, para o usuário preencher.
2. **Roteiro antes do visual.** Primeiro o que será dito e em quanto tempo; só depois como cada slide sustenta essa fala.
3. **Uma ideia por slide.** Se um slide precisa de duas frases para ser explicado, são dois slides, ou um deles vai para o apêndice.

Siga as etapas em ordem. Cada uma tem um resultado concreto que alimenta a próxima.

## Etapa 0: enquadrar o pedido

Extraia do pedido, da conversa e da memória:

- **Plateia:** quem assiste e o que já sabe.
- **Objetivo:** o que a plateia deve fazer ou decidir ao final.
- **Tempo:** duração total da fala.
- **Quem apresenta.**
- **Formato de entrega.**
- **Idioma.**
- **Evento e data.**
- **Restrições:** o que não pode ser prometido, informações sigilosas, regras de marca.

Para o que faltar, use o padrão da tabela abaixo e registre a escolha como premissa. Não abra uma rodada de perguntas para algo que tem resposta convencional. Pergunte só o que muda tudo e não tem padrão, como "a apresentação é sobre qual dos dois produtos?".

| Ponto em aberto | Padrão |
|---|---|
| Duração | Pitch: 5 min. Resultados: 10 min. Aula: 20 min. Proposta comercial: 15 min. |
| Formato | 16:9 (1920×1080), com exportação para PDF |
| Apresentadores | 1 principal; um 2º só para a demo e as perguntas |
| Idioma | O da conversa |
| Apêndice | Sim, sempre que houver perguntas da plateia |

## Etapa 1: inventário de fatos

Leia tudo o que o projeto tem antes de pensar em slides:

- documentos e READMEs;
- pastas de dados, planilhas e pesquisas;
- modelo financeiro;
- código (o que o produto faz hoje);
- memória de sessões anteriores;
- arquivos que o usuário anexou.

Monte um inventário em um arquivo de rascunho, uma linha por fato:

| Fato | Valor | Fonte (arquivo:linha ou URL) | Status |
|---|---|---|---|

Os status possíveis são **confirmado**, **derivado** ou **a confirmar**.

Ao montar o inventário:

- **Recalcule os derivados.** Margem, ticket médio, tamanho de mercado e taxas de conversão devem ser refeitos a partir dos números de origem. Se a conta não fechar, a fonte tem erro; avise o usuário.
- **Cruze as fontes.** Se dois documentos discordam, por exemplo dois modelos financeiros, use o mais recente e diga qual descartou e por quê. Confira também datas e períodos de pesquisa.
- **Separe o que existe do que é plano.** Confira no código o que o produto faz hoje. O que ainda não existe só aparece como próximo passo ou roadmap, nunca como funcionalidade.
- **Não amplie as alegações.** Se a regra do projeto é não prometer algo (revisão humana, prazo, garantia), nenhum slide promete. Pesquisa de interesse ("81% querem") não é prova de uso.
- **Trate os dados pessoais.** Currículos, nomes de clientes, e-mails e telefones não vão para o deck sem consentimento. Veja [references/midias.md](references/midias.md).

O inventário é a base para checar cada número na Etapa 7 e para a lista de pendências na Etapa 8.

## Etapa 2: roteiro falado

Escolha a estrutura pelo tipo de apresentação em [references/estruturas.md](references/estruturas.md). Lá estão pitch, resultados, aula, proposta comercial e atualização para a diretoria, com a divisão de tempo de cada uma.

Escreva a fala slide a slide, com a faixa de tempo no formato `[m:ss–m:ss]`. Regras:

- **Velocidade de fala:** cerca de 130 a 150 palavras por minuto.
- **Folga:** o roteiro inteiro deve ocupar no máximo 90% do tempo, porque nervosismo e transições comem tempo.
- **Ritmo:** em pitch, um slide a cada 20 a 40 segundos. Em aula, de 1 a 2 minutos por slide.
- **Diferencial:** é o que as fontes provam de mais forte em comparação aos concorrentes, não o que soa melhor. Logo depois dele, mostre a prova (a demo ou um dado).
- **Pedido explícito:** o roteiro termina com o que a plateia deve fazer (investir, aprovar, testar, contratar), mesmo que o valor fique como `[pedido]` para o usuário preencher.
- **Apêndice:** liste as 5 a 8 perguntas que essa plateia provavelmente fará e prepare um slide de apoio para as mais prováveis. O apêndice fica depois do slide de fechamento e não conta no tempo.
- **Plano B:** diga nas notas o que cortar se o tempo apertar.

Se o usuário pediu só o roteiro, entregue-o aqui com as premissas e pare.

## Etapa 3: formato e ferramenta

Escolha nesta ordem:

1. **Tipo de artefato Slides.** Se o servidor `claude-artifacts` estiver disponível, chame `guide` com `intent: "slides"` e siga o tipo que ele indicar: `create_from_type` e depois as instruções do próprio tipo. Esse tipo exporta PDF e PPTX (Share › Export), aceita notas do apresentador e vídeo, e o usuário pode editar pela página.
2. **Skill pptx.** Use se o usuário pediu explicitamente um arquivo .pptx.
3. **HTML com PDF.** Sem nenhum dos dois, faça uma página HTML por slide em 1920×1080 com CSS compartilhado e gere o PDF por um navegador sem interface, se houver um.

O que se aprendeu usando o tipo Slides (confira contra as instruções atuais do tipo, que prevalecem):

- **Estrutura:** um arquivo por slide, cada um com uma única `<section>`. A fala vai num `<aside>` (notas). Um CSS compartilhado é declarado no manifesto do deck.
- **Imagens e vídeos:** envie com `upload_asset` e referencie pelo caminho devolvido, como `/_blob/<id>`. O tool só aceita arquivos que a sessão pode ler, então copie antes para o scratchpad o que estiver em Downloads ou na Área de Trabalho.
- **Vídeo:** entra como `<img src="<quadro parado>" data-video="<clip>">` e toca sozinho quando o slide aparece.
- **Antes de republicar:** o usuário pode ter editado pela página. Releia os arquivos que vai substituir e publique sobre a versão atual, em modo patch.

## Etapa 4: identidade visual

Siga [references/design.md](references/design.md): onde achar fontes, cores e logo no projeto, a escala de tipos, a regra de um destaque por slide, o ritmo de fundos e a assinatura de rodapé. Se o projeto não tiver identidade, use a paleta neutra descrita lá e diga isso ao usuário.

## Etapa 5: montar os slides

- **Componentes:** um CSS compartilhado com poucos componentes reutilizados (cartão, número grande, passos, tabela, rodapé). Assim o deck fica consistente e fácil de mudar.
- **Título:** cada slide tem um título que é uma frase com a conclusão, como "O candidato não sabe o que a vaga quer ouvir". Nunca só o assunto, como "Problema".
- **Rodapé de fonte:** todo slide com dado traz a fonte em letra pequena.
- **Lacunas:** ficam visíveis e marcadas (`[__]`, `[curso · papel]`, `[pedido]`, `[e-mail]`), nunca como número aproximado.
- **Notas de cada slide:**
  - a faixa de tempo;
  - a fala completa;
  - o que fazer se o tempo apertar;
  - a resposta pronta para a pergunta mais provável sobre aquele slide;
  - o que ainda precisa ser confirmado.

## Etapa 6: mídias

Prova visual vale mais que afirmação. Veja [references/midias.md](references/midias.md) para:

- antes e depois a partir de PDFs (rasterizar e não usar a camada de texto);
- QR code com UTM, conferido por leitura;
- capturas de tela;
- demo em vídeo de 30 a 40 segundos com legendas e destaques.

Os scripts estão em `scripts/` (macOS, sem dependências além de ffmpeg para vídeo):

| Script | Para quê |
|---|---|
| `scripts/midia.swift pdf …` | Página de PDF → PNG (também remove a camada de texto de PDFs mascarados) |
| `scripts/midia.swift qr …` | QR code na cor da marca |
| `scripts/ler-qr.swift` | Lê o QR gerado para conferir o link |
| `scripts/video/quadros.sh` | Folha de quadros de um vídeo, para escolher os cortes e conferir o resultado |
| `scripts/video/cartelas.swift` | Cartelas e legendas na identidade visual, a partir de um JSON |
| `scripts/video/montar-demo.sh` | Monta a demo a partir de uma tabela de cenas, sem áudio |

## Etapa 7: verificar

Antes de entregar, confira:

- [ ] **Visual:** cada slide renderizado, com captura de tela se houver navegador disponível. Nada de texto estourando, sobreposto ou cortado. Se não deu para renderizar, diga isso na entrega.
- [ ] **Números:** todo número do deck está no inventário com fonte, e os derivados foram recalculados.
- [ ] **Tempo:** a soma das faixas cabe no tempo, com folga.
- [ ] **Dados pessoais:** nenhum nome, e-mail, telefone ou URL pessoal em imagem, vídeo ou PDF, quadro a quadro no caso de vídeo.
- [ ] **QR code:** o link lido no QR é o esperado.
- [ ] **Vídeo:** duração e trilhas conferidas (sem áudio, se pedido).
- [ ] **Alegações:** nada promete funcionalidade que não existe nem algo que a regra do projeto proíbe.

## Etapa 8: entregar

Escreva para o usuário, e só depois do trabalho feito:

1. **Onde está:** o link do deck e como exportar o PDF, além dos arquivos locais (vídeo, mídias) e onde guardá-los. O scratchpad pode ser apagado; copie para a Área de Trabalho ou para a pasta do projeto o que precisa sobreviver.
2. **Mapa de tempo:** uma tabela com cada bloco e seu tempo.
3. **Pendências:** cada lacuna e em que slide está.
4. **A confirmar:** dados de origem duvidosa, consentimento, preços de concorrentes, marca registrada.
5. **Premissas:** o que foi assumido na Etapa 0 e na Etapa 1.

Seja curto: o deck e as notas já contêm o detalhe.
