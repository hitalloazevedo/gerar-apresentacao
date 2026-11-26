# Identidade visual e regras de layout

## Onde achar a identidade no projeto

Procure nesta ordem e anote o que encontrar (com o arquivo de origem):

- **Fontes:**
  - `package.json` e `node_modules/@fontsource/*`;
  - `next/font` em `layout.tsx` ou `_app.tsx`;
  - `@import` de Google Fonts no CSS global;
  - `fontFamily` em `tailwind.config.*`.
- **Cores:**
  - variáveis CSS (`:root { --primary: … }`) em `globals.css`;
  - `theme.extend.colors` no Tailwind;
  - tokens de design (`tokens.json`);
  - manual de marca em `docs/`.
- **Logo e símbolo:**
  - `public/` (`logo.svg`, `favicon.svg`, `icon.svg`);
  - componentes como `Logo.tsx`;
  - o `<svg>` inline no cabeçalho do app.
- **Tom de voz:** os textos da landing page e da interface, para manter o mesmo vocabulário.
- **Sistemas de design publicados:** se o servidor de artefatos listar algum, use-o em vez de reconstruir.

Se não houver identidade, use esta paleta neutra e avise o usuário:

| Papel | Cor |
|---|---|
| Fundo escuro | `#111827` |
| Fundo claro | `#F9FAFB` |
| Texto | `#111827` / `#F9FAFB` |
| Destaque | `#2563EB` |
| Secundário | `#6B7280` |

Fonte: Inter 500/700, ou a fonte do sistema.

## Regras

Cada regra existe para que alguém no fundo da sala entenda o slide em 3 segundos.

- **Escala de tipos (em 1920×1080):** só cinco tamanhos, 120 / 72 / 44 / 32 / 24 px. Use 120 para o número-herói ou o título de capa, 72 para os títulos, 44 para os subtítulos e números de apoio, 32 para o texto e 24 para fonte e rótulo. Nada abaixo de 24 px na tela principal.
- **Um destaque por slide:** a cor de destaque marca uma coisa (o número, a palavra-chave, a frase final). Se tudo é laranja, nada é.
- **Ritmo de fundos:** alterne fundo escuro, claro e, raramente, da cor de destaque para marcar a troca de bloco da narrativa. Capa, demo e fechamento em fundo escuro funcionam bem.
- **Pouco texto:** no máximo cerca de 30 palavras visíveis por slide no pitch (o resto vai nas notas). O apêndice pode ser denso, porque é consultado, não lido em voz alta.
- **Números grandes:** um número com rótulo curto embaixo e fonte no rodapé. Arredonde só para exibir, nunca o dado em si.
- **Gráficos:** uma mensagem por gráfico, dita no título. Rótulo direto na série em vez de legenda e eixos discretos. Use a skill `dataviz`, se existir, para cores e marcações.
- **Rodapé fixo:** marca (símbolo e nome) à esquerda e fonte dos dados à direita, sempre na mesma posição.
- **Animação:** entrada leve e escalonada (aparecer e subir alguns pixels) é suficiente. Nada que atrase a fala.
- **Imagens de produto:** captura em boa resolução com bordas arredondadas e sem a barra do navegador. Destaques em retângulo na cor da marca, nunca setas desenhadas à mão.
- **QR code:** no mínimo 300 px de lado, escuro sobre branco, com zona de silêncio, e uma frase de chamada embaixo ("Teste agora: aponte a câmera").
- **Acessibilidade:** contraste de pelo menos 4,5:1 no texto e `alt` descritivo em toda imagem.
