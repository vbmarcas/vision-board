# Pedido · Separar fotos por área com SigLIP 2 (decisão 48, 21/12/2026)

Quem faz: a sessão "lumea-servidor-ia", no Windows. O Gerente revisa e sobe.

## Por quê

O app Lumea separa as fotos que a pessoa importa (estilo Pinterest) em 10 áreas da vida e nos subtemas delas. Hoje isso usa só as etiquetas da Vision da Apple, e quase tudo cai em "Sem área".

O motor novo (item 54 de `pedidos/PROGRAMADOR.md`) usa o **SigLIP 2**, comparando a foto com frases de cada área ("zero-shot"):
- licença Apache 2.0;
- roda no iPhone;
- sem custo.

O Programador escreve o Swift. Você prepara o modelo, as frases, os vetores e os limites.

## O que entregar

1. **Modelo:** `google/siglip2-base-patch16-256`, do Hugging Face. Se o texto em português ficar fraco, compare com a versão multilíngue `google/siglip2-base-patch16-naflex` ou equivalente e diga qual escolheu e por quê.
   - Instale no venv novo `.tmp/siglip/`, com Python 3.12: `torch` CPU, `transformers` e `pillow`.
   - Os downloads são do PyPI e do Hugging Face, fontes oficiais. Não instale mais nada.
2. **Frases por área e subtema:** 6 a 10 por área, em PT-BR e EN. Exemplos: "foto de inspiração de carreira, escritório elegante", "a vision board photo of a cozy home".
   - As áreas e os subtemas vêm de `Core/Sources/LumeaCore/LifeArea.swift`, `ImageSubthemes.swift` e do `manifest.json` do pacote.
   - Salve em `ferramentas/siglip/frases.json`.
3. **Vetores das frases:**
   - normalizados e com a média por área e por subtema;
   - em `App/Lumea/Resources/Classificador/areas_siglip.json`, com dimensão, versão do modelo e data;
   - em float com 4 casas, para o arquivo ficar pequeno.
4. **Calibração:**
   - Rode o modelo de imagem em PyTorch nas 252 fotos de `App/Lumea/Resources/Imagens/`, usando a área do `manifest.json` como gabarito.
   - Escolha o **limite** de nota e a **folga** sobre a 2ª área. Meta: **85% certas e no máximo 10% sem área**.
   - Se não chegar lá, melhore as frases. Mostre a matriz de confusão por área.
   - Salve os limites em `areas_siglip.json`.
   - **Cuidado com o sobreajuste:** reserve 1/3 das fotos só para a nota final.
5. **Teste com estilo Pinterest:** o pacote é de fotos limpas, e as dela são de Pinterest (frases, colagens, decoração, comida, carros, moda).
   - Faça de 30 a 50 imagens de teste **sem baixar nada de terceiros**, com recortes, filtros e texto escrito por cima das fotos do pacote.
   - Diga a nota nesse conjunto. As imagens ficam em `.tmp/`, fora do repositório.
6. **Script de conversão para o Mac:** `ferramentas/siglip/converter_coreml.py` converte só o **codificador de imagem** para `SigLIPImagem.mlpackage`:
   - em `coremltools`, `mlprogram`, iOS 17+;
   - com pesos em 8 bits se a perda de nota for menor que 1 ponto;
   - entrada de imagem 256×256 com a normalização certa, e saída do vetor já normalizado.
   - **Conferência:** o script calcula o vetor de 5 fotos do pacote e compara com os vetores de referência de PyTorch, que você salva em `ferramentas/siglip/referencia.json`. A diferença tem que ser menor que 0,01.
   - Instrução curta no topo do script para o Claude do Mac: `pip install` e o comando. O `.mlpackage` vai para `App/Lumea/Resources/Classificador/`.
   - Diga o tamanho final.
7. **Licença:** acrescente o aviso do SigLIP 2 (Apache 2.0, Google) em `docs/IMAGENS_LICENCAS.md`, numa seção nova "Modelo de separação de fotos", e o texto curto para a tela de créditos do app.
8. **Relato:** `.relatos/classificador-siglip.md`, com:
   - o modelo escolhido;
   - as notas (calibração, reserva e Pinterest);
   - os limites;
   - os tamanhos;
   - o que fica para o Mac.

## Regras

- Não suba nada para o GitHub. Faça commit local na main com `[skip ci]`: o Gerente sobe.
- Não ponha no repositório os pesos do modelo nem as imagens de teste. O `.mlpackage` só nasce no Mac.
- Nada de IA paga nem de serviço na nuvem (decisão 36). Nada de rosto nas imagens de teste.
- Não mexa em Swift: é do Programador. Se precisar combinar o formato do JSON, mande a proposta ao Gerente.

## Rodada 2 · Área Estudos (decisão 51, 21/12/2026)

- **Por quê:** o app ganha a 11ª área, **Estudos** (chave `studies`): idiomas, leitura, cursos, faculdade, provas e concursos. A Vanessa quer que fotos de livro, leitura, leitor digital (Kindle) e idiomas caiam nessa área. Desenvolvimento pessoal fica com disciplina, hábitos, autoconhecimento e mente.
- **Antes:** atualize o seu ramo com a `main` (`git fetch` e `merge origin/main`).
- **Regra nova da Vanessa (decisão 52):** "sempre quando tiver paisagens assim, na maior parte está relacionada à questão de viagens... se for um rio, se for uma cachoeira, uma paisagem assim de cidade, está relacionada a viagens". Paisagem vai para Viagens: rio, cachoeira, montanha, praia, lago, cidade vista de cima ou de longe.
  - Tire das outras áreas as frases de paisagem (pôr do sol na montanha em Espiritualidade, natureza em Lazer etc.) e reforce Viagens.
  - Meça antes e depois quantas paisagens da calibração caem em Viagens.
- **A lista final de áreas vem da pesquisa P6** (`docs/pesquisa/AREAS_E_FOTOS.md`), que pode trazer outras além de Estudos. Já pode fazer a regra das paisagens e as frases de Estudos. Gere o `areas_siglip.json` final só quando o Gerente mandar a lista.
- **O que entregar:**
  1. em `ferramentas/siglip/frases.json`, umas 22 frases de Estudos (pilha de livros na mesa, leitor digital na cama, caderno e notebook de estudo, cartões de vocabulário, livro de inglês, biblioteca, aula online, anotações etc.), sem rosto e sem marca no texto. Tire de `personal_growth` as frases de livro e leitura que passam para Estudos;
  2. `App/Lumea/Resources/Classificador/areas_siglip.json` gerado de novo, com as 11 áreas, no mesmo formato;
  3. a calibração de novo:
     - reclassifique como Estudos as fotos da calibração que mostram livro ou estudo, e liste quais no relato;
     - mantenha a reserva de 1/3;
     - informe acerto, "sem área" e o pior par de áreas que se confundem;
  4. o teste no estilo Pinterest refeito, com algumas fotos de estudo.
- **Downloads:** use só o que já está em `.tmp/siglip`. Se precisar baixar algo novo, pare e relate.
- **Entrega:** commit num ramo `classificador-estudos`, sem push na `main`. Avise o Gerente com os números.

