# Visualizações em áudio no 1º envio: como fazer

> **Decidido em 10/12/2026 (decisão 17): na 1.0, só a montagem por blocos.** A personalizada por IA foi para o banco de ideias. As seções sobre a personalizada ficam abaixo apenas como registro.

Data: 10/12/2026. Decisão 9: entram na primeira versão. O estilo está em `GUIA_ESTILO_VISUALIZACOES.md`.

## As quatro peças de cada faixa

| Peça | De onde vem | Cuidado |
|---|---|---|
| **Roteiro** | IA escreve seguindo o guia de estilo; Vanessa revisa | Nada copiado do Portal; sem promessa de cura ou de dinheiro (Apple 1.4.1) |
| **Voz** | Voz de IA com licença comercial · locutora contratada · a própria Vanessa | Licença por escrito para uso em app pago; nunca imitar voz de pessoa real |
| **Música de fundo** | Composição encomendada · gerador de música por IA com licença comercial · biblioteca de trilhas com licença que cubra **app** | Muitas licenças de trilha excluem apps em que a música é o valor principal: conferir a de cada uma |
| **Mixagem** | Voz 8 a 25 dB acima da música, entrada da voz em 0 a 2 s, cauda de até 40 s (medidas do guia) | Feita uma vez no computador, ou no próprio iPhone (ver B) |

Cada faixa existe em **3 idiomas (PT, EN, ES)**. Com voz de IA, isso custa pouco; com locutora, triplica o custo.

## Dois formatos

### A) Biblioteca fixa (recomendado para o 1º envio)

- **De 8 a 12 faixas**, produzidas uma vez. Temas: manhã, noite/sono, dinheiro e carreira, amor, saúde, propósito, gratidão e "o seu futuro eu".
- Duração de 7 a 15 minutos, mais 2 ou 3 versões curtas de 3 minutos para quem tem pressa.
- Vão num servidor de arquivos e são baixadas ao tocar, com cópia para ouvir offline. As 2 primeiras ficam embutidas no app para o 1º minuto.
- **Custo:** fixo, só na produção. O custo por usuário é perto de zero.
- **Loja da Apple:** nenhum dado da pessoa vai para IA, então dispensa a tela de consentimento de IA.

### B) Visualização personalizada ("a sua")

- A pessoa escreve o sonho, ou usa o que respondeu no quiz. A IA escreve o roteiro e a voz de IA grava.
- **A música é tocada pelo próprio iPhone**, embaixo da voz. O servidor só gera a voz.
- **Custo por geração:** texto da IA + voz da IA, cobrado por caractere. A pessoa espera de 30 a 90 s.
- **Exige:**
  - tela de consentimento de IA (Apple 5.1.2(i));
  - moderação do texto;
  - limite de créditos.
- **É o recurso que mais diferencia.** O concorrente que cobra mais tarde (Aya) entrega exatamente isso antes do paywall.

## Recomendação

**A no 1º envio, com B como 1 visualização personalizada premium**, se couber no prazo. Se apertar, B vai para a 1.1 e A sai sozinho.

**Ordem de trabalho:**
1. Vanessa aprova 1 roteiro-piloto de 7 minutos.
2. Escolher voz e música com 2 ou 3 amostras.
3. Produzir as faixas.
4. Só então o código do player.

O player é simples: tocar, pausar, avançar 15 s, temporizador para dormir, tela bloqueada, fones e AirPods.

## Decisões para você

1. **Formato.**
   - A) Biblioteca fixa no 1º envio, e a personalizada na 1.1.
   - B) Fixa + personalizada já no 1º envio.
   - Recomendo **A**, porque o 1º envio sai mais cedo e a personalizada entra com dados de uso.
2. **Voz.**
   - A) Voz de IA com licença comercial.
   - B) Locutora contratada.
   - C) A sua voz.
   - Recomendo **A** para os 3 idiomas, ouvindo amostras antes. C é a mais autoral, mas só em português.
3. **Música.**
   - A) Gerador de música por IA com licença comercial.
   - B) Compositor encomendado.
   - C) Biblioteca de trilhas.
   - Recomendo **B ou A**, conferindo a licença antes. A C costuma excluir uso em app.

---

## Custos (pesquisados em 10/12/2026)

Medida usada nas contas: 10 minutos de visualização ≈ 750 palavras ≈ 4.500 caracteres. O ritmo de ~75 palavras por minuto vem do guia de estilo. Câmbio: US$ 1 = R$ 5,73.

| Peça | Preço | Por visualização de 10 min | Fonte |
|---|---|---|---|
| Texto pela IA (Claude Haiku 5.5) | US$ 0,10 por milhão de tokens de entrada, US$ 0,50 de saída | **~US$ 0,001** (um décimo de centavo) | Tabela da Anthropic, nov/2026 |
| Texto pela IA (Claude Sonnet 5.5, mais caprichado) | US$ 2 / US$ 10 por milhão | ~US$ 0,02 | idem |
| Voz de IA (ElevenLabs) | US$ 0,04 a 0,10 por 1.000 caracteres (fontes de terceiros, conferir na página oficial) | **US$ 0,18 a 0,45** (R$ 1 a 2,60) | [guia](https://www.activepieces.com/blog/elevenlabs-pricing-2026-plans-credits-and-costs), [página oficial](https://elevenlabs.io/pricing/api) |
| Voz de IA (OpenAI gpt-4o-mini-tts) | ~US$ 0,015 por minuto (estimativas) | ~US$ 0,15 | [OpenAI](https://developers.openai.com/api/docs/models/gpt-4o-mini-tts); páginas em outros idiomas indicam que o modelo vai ser descontinuado |

**Conclusão: o custo é a VOZ, não o texto.**

### A conta por assinante

Receita líquida por mês, já descontados os 15% da Apple:
- **anual US$ 39,99:** ~US$ 2,83;
- **mensal US$ 7,99:** ~US$ 6,79.

| Uso | Custo/mês | % da receita do anual | % da receita do mensal |
|---|---|---|---|
| 1 visualização personalizada por meta, refeita a cada revisão trimestral (≈1 por mês) | US$ 0,16–0,47 | 6–17% | 2–7% |
| 4 por mês | US$ 0,64–1,88 | 23–66% | 9–28% |

**Regra proposta:**
- a visualização personalizada é **gravada uma vez por meta e fica salva no aparelho**, funcionando sem internet;
- ela é refeita só na revisão da meta, ou com créditos avulsos.

Assim o custo fica controlado.

## Dá para gerar sem custo de API? Em parte, sim

### 1. Texto: dá, de graça, com a IA da própria Apple

- **IA dentro do iPhone (Foundation Models).**
  - **Pode:** é gratuita, funciona sem internet e aceita português e espanhol.
  - **Limites:**
    - só funciona em aparelhos com Apple Intelligence: iPhone 15 Pro, linha 16 em diante e Air ([Apple](https://support.apple.com/en-us/121115)); quem tem iPhone mais antigo fica de fora;
    - a memória de trabalho é curta: 4.096 tokens no total ([Apple](https://developer.apple.com/documentation/foundationmodels/managing-the-context-window.md)). Um roteiro de 10 minutos precisa ser gerado em partes;
    - é um modelo pequeno, então a profundidade espiritual precisa ser testada.
- **IA da Apple na nuvem (Private Cloud Compute).**
  - Anunciada no WWDC 2026 para o iOS 27: **sem custo de API** para apps do Small Business Program com menos de 2 milhões de primeiros downloads ([Apple, guia do iOS 27](https://developer.apple.com/wwdc26/guides/ios/), [sessão](https://developer.apple.com/videos/play/wwdc2026/241/)).
  - **Limites:** exige uma autorização (entitlement) da Apple, e as condições finais **não foram conferidas**, porque as fontes são de junho, ainda na fase beta.
- **De qualquer forma, o texto já custa quase nada** (~US$ 0,001). Usar a IA da Apple economiza pouco dinheiro, mas tira a dependência de chave e de servidor para o texto.

### 2. Voz: de graça, só com voz robótica

- A voz do próprio iPhone (AVSpeechSynthesizer) é grátis, funciona sem internet e consegue gravar o áudio para misturar com a música.
- **A qualidade é de leitor de tela, ruim para meditação**, e as vozes melhores precisam ser baixadas pela pessoa. A licença dessas vozes para uso comercial também **não ficou clara**: há uma pergunta sem resposta no fórum da Apple.
- **Não recomendo como voz principal.**

### 3. O caminho que recomendo: "montagem por blocos" (grátis por usuário, voz boa)

- Gravar **uma vez**, com voz boa (de IA com licença ou locutora), **blocos curtos** de 30 s a 2 min:
  - abertura;
  - respiração;
  - relaxamento;
  - **cenas por área da vida** (saúde, dinheiro, amor, carreira, espiritualidade nas três linguagens: neutra, universal e cristã);
  - encontro com o "eu do futuro";
  - afirmações;
  - gratidão;
  - retorno.
- **O app monta a visualização de cada pessoa juntando os blocos** que combinam com as respostas dela: área, fé, duração e momento do dia (manhã ou noite).
- A música toca por baixo, no próprio iPhone.
- **Toque autoral:** a pessoa **grava as próprias afirmações na própria voz** (como o método 3-6-9 da Myla), e o app encaixa essa gravação na visualização. É grátis e muito pessoal.
- **Custo:** só a produção, uma vez. Exemplo: 80 blocos × 1 min × 3 idiomas = 240 min de voz ≈ US$ 5 a 15 em voz de IA. Com locutora, o valor é o do orçamento dela.
- **Custo por usuário: zero.** Funciona sem internet e não manda dados para IA, o que dispensa a tela de consentimento.
- **Limite:** a visualização fala da **área** ("a sua saúde, o seu corpo forte"), não das palavras exatas da pessoa ("a sua casa na praia em Floripa"). Essa fala sob medida fica para a personalizada da nuvem.

## Proposta de desenho para o 1º envio

| Camada | Para quem | Custo por usuário |
|---|---|---|
| **Montagem por blocos** + afirmações na voz da pessoa | Todos (parte no grátis, completa no premium) | Zero |
| **Visualização sob medida** (IA escreve com as palavras da meta + voz de IA), 1 por meta, salva no aparelho | Premium, com limite | ~US$ 0,16–0,47 por visualização gerada |

---

## Voz e música só por IA ou banco livre, sem contratar ninguém (decisão 18, 10/12/2026)

Vanessa: "eu quero tudo de IA ou de banco de dados que a gente possa usar no aplicativo [...] Eu não quero ter que contratar alguém para compor [...] principalmente sem custo."

### De onde vêm as músicas do Vision Board++

A tela "Escolher Música" (vb_097) lista "A New Beginning", "Buddy", "Clear Day", "Creative Minds", "Cute", "Energy", "Happy Rock", "Hey!"... Esses nomes coincidem com faixas do **Bensound**, um banco de músicas "royalty free". **Inferência minha, não confirmada.** Há também "Adicionar da Minha Biblioteca", que usa as músicas do próprio iPhone da pessoa.

**O Bensound não é livre para app:**
- o plano grátis exige crédito ao autor e não cobre anúncios;
- só os planos pagos dispensam o crédito;
- não achei a regra para música dentro de app.

Fontes: [FAQ Bensound](https://bensound.com/faq), [resumo de licença](https://licenseorg.com/guide/music-audio/bensound).

### Música: opções sem custo

| Opção | Custo | Licença | Avaliação |
|---|---|---|---|
| **A) Música gerada pelo próprio app**: sons longos e graves sintetizados pelo código do iPhone (o mesmo tipo de som que medimos no Portal: notas sustentadas e um grave em torno de 90 Hz) | Zero | É nossa: não há licença de terceiros | **Recomendado como base.** Combina com meditação, funciona sem internet e não tem risco jurídico |
| **B) Faixas ambientes geradas por IA aberta (Stable Audio)** | Zero, rodando no computador | Licença comunitária: uso comercial grátis para quem fatura menos de US$ 1 milhão por ano. **Conferir o arquivo de licença da versão usada** | Para dar variedade (chuva, mar, cristais). Fontes: [Stability](https://stability.ai/license), [explicação deles](https://stability.ai/explainers/stable-audio-vs-competitors-licensing-export-rights-and-self-hosting-compared) |
| C) Banco livre (Pixabay Music) | Zero | Permite usar dentro de uma obra maior, como um app; proíbe a faixa isolada. Diz que uso comercial "provavelmente" pede consentimento. Há risco de reclamação automática (Content ID) em vídeos de divulgação | Usar só com cautela. Fonte: [licença Pixabay](https://pixabay.com/service/license/) |
| D) Gerador de música comercial (Suno, ElevenLabs Music etc.) | Só nos planos pagos | Plano grátis = uso não comercial | Só se A e B não bastarem |

### Voz: opções

| Opção | Custo | Licença | Avaliação |
|---|---|---|---|
| **A) Kokoro (voz de IA aberta), rodando no computador** | Zero | Os pesos da voz são Apache 2.0, que permite uso comercial. Nós distribuímos só o **áudio gerado**, e não o programa, então a parte GPL citada num fórum não nos atinge. **Leitura minha** | **Testar primeiro.** Falta ouvir a qualidade do português do Brasil. Fontes: [modelo](https://huggingface.co/hexgrad/Kokoro-82M) |
| **B) ElevenLabs, plano Starter (1 a 4 meses)** | ~US$ 5–6 por mês. São cerca de 108 mil caracteres para 80 blocos × 3 idiomas, então de 1 a 4 meses, conforme o plano | Uso comercial só nos planos pagos, e só para o que for gerado durante a assinatura | Voz mais expressiva. Fontes: [preços](https://www.elevenlabs.io/pricing), [resumo](https://dupple.com/learn/is-elevenlabs-free) |
| C) Voz do próprio iPhone | Zero | A licença comercial não está clara | Robótica; não recomendo |

### Recomendação

- **Música:** A como base + algumas texturas de B, depois de conferir a licença.
- **Voz:** gerar 1 bloco-piloto com **Kokoro (grátis)** e outro com **ElevenLabs**. Você ouve os dois e decide se a diferença vale ~US$ 6 a 24 no total.
