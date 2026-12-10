# Pesquisa de mercado e recomendação — App de Vision Board

**Data:** 09/12/2026 · **Status:** aguardando aprovação · **Nenhuma linha de código foi escrita.**

Conceito de partida: *See it. Plan it. Become it.*

> Como ler: os dados das lojas da Apple foram lidos em 09/12/2026. Números de downloads e receita de concorrentes são **estimativas de terceiros** (AppGoblin, Adapty, Sensor Tower), em faixas grosseiras. Preços de IA mudam com frequência; confirmar na página oficial antes de contratar. As fontes estão no fim do documento.

---

## 1. Conclusão

1. **A ideia é viável, mas não como "mais um app de vision board".** O nicho puro de vision board é pequeno e fragmentado:
   - os maiores apps têm 3 a 5 mil avaliações nos EUA;
   - a receita estimada fica abaixo de US$ 10 mil/mês por app.

   Os apps vizinhos, que vivem de recorrência, são de 100 a 1.000 vezes maiores: I am (742 mil avaliações), Motivation (1,1 milhão), Finch (784 mil), Structured (170 mil).
2. **A demanda é real e está crescendo, mas é muito sazonal.** Média anual do termo "vision board" no Google Trends, de 2022 para 2026:
   - EUA: 21 → 34;
   - Brasil: 4 → 33;
   - Espanha: 6 → 29.

   O pico cai entre o fim de dezembro e janeiro, em um volume de 4 a 8 vezes o do meio do ano.
3. **A lacuna é clara e é exatamente a proposta de vocês.** Nenhum concorrente relevante liga o mural a **metas → etapas → ações diárias → revisões periódicas**:
   - o único que tenta (Horizons) está parado desde nov/2024, só em inglês e sem widgets;
   - nenhum oferece revisões estruturadas (semanal, mensal);
   - nenhum guia o usuário até o **Photo Shuffle**.
4. **O maior problema do nicho é confiança.** As principais reclamações são:
   - paywall logo na abertura;
   - recurso pago que não funciona;
   - mural perdido;
   - suporte que não responde.

   Ser **confiável e honesto no paywall** já é diferencial.
5. **Recomendação:** seguir para um MVP enxuto, posicionado como *"o vision board que vira plano"*. A arquitetura recomendada é a nativa, desde que haja um Mac no ciclo de desenvolvimento (seção 9). O lançamento comercial deve mirar o pico de dez/2027–jan/2028, com uma versão de aprendizado antes.

---

## 2. Concorrência direta (apps de vision board, App Store EUA)

| App | Avaliações EUA | Preço (EUA) | Destaques | Fraquezas |
|---|---|---|---|---|
| Vision Board Perfectly Happy | 4,8 (4,6 mil) | US$ 10,99/mês · 58,99/ano (o mais caro) · BR R$ 59,90/mês | Afirmações com voz, música, widgets, diário de gratidão, PT/ES | Sem plano de ação; receita estimada < US$ 1 mil/mês (Adapty) |
| Vision Board & Goal Tracker (Sovereign) | 4,7 (3,8 mil) | US$ 6,99/sem · 19,99/ano · 49,99 vitalício | Widgets na tela de bloqueio, planner de metas | Só inglês; murais que sumiram; suporte ausente |
| Vision Board ++ (Hero21) | 4,9 (3,1 mil) · BR 5,0 (489) | US$ 2,99–4,99/sem · 18,99–29,99/ano | iCloud, iPad, visionOS, afirmações com IA, 26 idiomas | Foco em afirmações, não em plano |
| Vision Board 2027 (Olga Iunakova) | 4,6 (2,7 mil) | US$ 2,99/sem · 24,99/ano · 34,99 vitalício | Áreas da vida (Bagua), PT/ES | Bugs, compras que não funcionam, suporte inativo |
| Dreamer | 4,7 (1,1 mil) · BR 4,9 (~1,9 mil) | vitalício US$ 19,99 · BR R$ 59,90–79,90 | Forte no Brasil, imagens por IA, Apple Watch | Paywall agressivo; cobrança no início do teste (review BR) |
| Horizons | 4,7 (416) | US$ 12,99/ano | **Cada meta com mural + ações recorrentes + diário** (o mais próximo da proposta) | Parado desde 2024, só inglês, sem widgets |
| Vision Board Maker (Uinside) | 4,6 (293) | US$ 39,99 | **Wallpaper de bloqueio/início a partir do mural**, 5 widgets, sem conta | Sem plano de ação; iPad só retrato |
| Apps "AI-first" (Lucky Girl, SuccessKit, Dremai etc.) | < 10 avaliações | US$ 9,99 único a 12/ano | Imagens por IA | **Nenhum ganhou tração**: IA sozinha não sustenta |

**Benchmarks vizinhos**, que são a régua real de preço e escala:

| App | Preço anual (EUA) | Avaliações | Observação |
|---|---|---|---|
| I am | US$ 47,99–69,99 | 742 mil | Vive só de widgets e afirmações |
| Finch | US$ 34,99–69,99 | 784 mil | ~9,7 milhões de usuários ativos nos EUA (Sensor Tower) |
| Structured | US$ 9,99–49,99 | 170 mil | Planejamento do dia com IA |
| Griply | US$ 47,90 | — | Metas → submetas → tarefas, mas sem nada visual |

**O que já está saturado:** editor de mural, biblioteca de imagens, afirmações e widgets na tela inicial. Todos têm.

**O que é raro ou não existe:**
- meta ligada ao mural com ações diárias;
- revisões periódicas;
- planejamento adaptativo;
- fluxo guiado do Photo Shuffle;
- PT/ES de qualidade com sincronização entre iPhone, iPad e Mac.

## 3. O que os usuários reclamam e pedem

Fonte: avaliações da App Store. O Reddit não retornou resultados úteis.

**Reclamações:**
1. Paywall na abertura ou limites gratuitos confusos. Exemplo: travar depois de 3 murais e perguntar "perco meus murais se cancelar?".
2. Recurso pago que não libera e "restaurar compras" que falha.
3. Perda de dados, travamentos, título que não salva.
4. Imagens fracas: com cara de banco de imagens, pouca diversidade, visual "feminino demais".
5. iPad mal suportado.
6. Suporte inexistente.

**Pedidos:**
- sincronização entre iPhone, iPad e Mac;
- várias fotos por meta, com rotação;
- progresso e notas por meta;
- campo de "missão" ou história pessoal;
- posicionamento livre no mural;
- importar do Pinterest ou Instagram;
- compartilhar o mural para visualização;
- temas neutros;
- compra única em vez de assinatura.

## 4. Demanda e sazonalidade (Google Trends, puxado em 09/12/2026)

| Mercado | Média anual 2022 → 2026 | Pico |
|---|---|---|
| EUA "vision board" | 21 → 34 | jan/26 = 100 |
| Brasil "vision board" | 4 → 33 | dez/24 = 100; dez–jan todo ano |
| Brasil "quadro dos sonhos" | em queda desde 2024 | o termo em inglês está substituindo |
| Espanha "vision board" | 6 → 29 | dez/24 e jan/26 |
| México "vision board" | 6 → 20 (estabilizando) | jan/26 |
| México "tablero de visión" | ~zero | **usar "vision board" na loja também em espanhol** |

Consequências para o projeto:
- A loja deve ser otimizada para o termo "vision board" nos três idiomas.
- As campanhas devem começar em meados de dezembro.
- O app precisa de **motivo para voltar em fevereiro**, que é onde entram o plano, as ações e as revisões.

## 5. Benchmarks de assinatura

Fontes: RevenueCat 2026 e Adapty 2026.

**Preço mediano em Saúde e Fitness:**

| Plano | Preço mediano |
|---|---|
| Semanal | US$ 4,99 |
| Mensal | US$ 9,99 |
| Anual | ~US$ 39,99 |

No Brasil, o preço anual fica por volta de 0,75 vez o dos EUA.

**Conversão e receita:**
- Teste grátis → pagante: 37,7% em Saúde e Fitness. Por região: 34% na América do Norte e 20–23% na América Latina.
- Planos anuais: **~60% da receita** em Saúde e Fitness.
- Retenção em 12 meses: semanal 1–2%, mensal 6–14%, anual 20–40%.

**Paywall e testes grátis:**
- Paywall rígido converte ~5x mais que o freemium em 35 dias (10,7% contra 2,1%). A retenção em 1 ano, porém, é igual (27% contra 28%).
- Paywall exibido **no fim do onboarding** converte ~4x mais que depois. Oferecer 2 opções de plano aumenta a conversão.
- Testes de 7 dias ou mais convertem melhor que os de 3 dias: 55% dos cancelamentos de testes de 3 dias acontecem no dia 0.

**Apps com IA:**
- Valor gerado no 1º ano é +41% maior.
- Cancelam ~36% mais rápido.

**Aquisição:**
- **Vídeos curtos de criadores (UGC) no TikTok e no Reels.** Exemplo: o app Copia chegou a ~100 mil downloads e US$ 25 mil/mês com cerca de 40 criadores. O número é autodeclarado.
- **Widget compartilhável.** Exemplo: o Locket chegou ao 1º lugar nos EUA sem verba de anúncio.
- **Apple Ads.** US$ 1.000 rendem ~65 assinantes no Brasil contra ~15 nos EUA. O dado é de fonte secundária.

---

## 6. Manter, modificar, retirar, adicionar

### Manter
- Editor de mural com fotos próprias, usando o seletor do sistema e sem acesso amplo à galeria.
- Áreas da vida.
- Objetivos → metas → etapas → ações diárias com checklist. **É o coração do diferencial.**
- Widgets na tela inicial e na **tela de bloqueio**.
- Exportar wallpapers e o **fluxo guiado do Photo Shuffle**. Não encontramos nenhum concorrente fazendo isso.
- Lembretes / Vision Moments.
- Revisões periódicas.
- Quiz inicial.
- EN/PT/ES.

### Modificar
- **Imagens por IA:** viram recurso premium com créditos, e não o centro do produto (os apps "IA-first" não decolaram). No v1, **nada de gerar imagem a partir do rosto do usuário**. Usar cenas e pessoas de costas ou sem rosto. Rosto envolve dado biométrico (LGPD/GDPR), risco de deepfake e a regra nova da Apple sobre imagens íntimas geradas por IA.
- **Biblioteca de imagens:** biblioteca **própria**, gerada por IA uma vez e curada (diversa, com temas neutros), em vez de Unsplash ou Pinterest. Custa quase nada por usuário e tem licença clara para o ASSET_LICENSES.md.
- **IA de planejamento:** um botão "transformar em plano" com estrutura fixa (metas, etapas, ações, prazos), revisável pelo usuário. **Não é um chatbot.**
- **Vision Moments:** a notificação mostra uma imagem do mural junto com a **próxima ação do dia**, e não uma frase genérica.
- **Quiz:** curto (5 a 7 telas). O resultado gera o 1º mural e o 1º plano, e o paywall aparece em seguida, sempre com a opção "continuar grátis".

### Retirar do MVP (vai para versões futuras)
- Planejamento **adaptativo** completo por IA → v1.1. No v1 entra só a revisão com sugestões simples.
- App de Mac com troca do papel de parede da mesa → v2. No v1 o Mac roda o app do iPad ("Designed for iPad"), sem trabalho extra.
- Atalho (Shortcuts) que troca o wallpaper sozinho → opcional depois. A ação é instável no iOS 18+.
- Biblioteca grande de afirmações com voz, música e "vídeo do mural" → fora. É território saturado e caro.
- Compartilhamento social dentro do app → fora. Exportar a imagem basta, e um feed social exige moderação e eleva a classificação etária.

### Adicionar
- **Paywall honesto:** núcleo gratuito utilizável, nada some ao cancelar, "restaurar compras" visível. É resposta direta à reclamação nº 1 do nicho.
- **Sincronização entre aparelhos** (iCloud) e **exportar/backup**.
- **Mural que mostra progresso:** um quadro "acende" ou ganha selo quando a meta avança, com comemoração ao concluir.
- **Temas neutros** além dos femininos, para ampliar o público.
- **Imagem compartilhável do mural** com uma marca discreta do app. É o motor viral barato, no modelo Locket.

## 7. Público e posicionamento

- **Público principal:** adultos de 25 a 45 anos, majoritariamente mulheres, mas com visual neutro. Cobre quem já faz vision board e quer **sair do mural e agir**, e quem usa planners mas precisa de **motivação visual**.
- **Mercados de lançamento:** EUA (EN) e Brasil (PT). Espanha e México (ES) vêm logo em seguida. O Brasil converte menos e paga menos, mas o anúncio é bem mais barato e há menos concorrência em PT.
- **Posicionamento:** *o vision board que vira plano*. Fica entre manifestação e produtividade, sem promessa mística: "veja, planeje, faça, revise". A frase *See it. Plan it. Become it.* encaixa perfeitamente.
- **Nome:** "Vision Board" é termo genérico e não serve como marca. Fazer a busca de anterioridade (INPI/USPTO/EUIPO) do nome comercial antes de registrar o app no App Store Connect. Esse é o seu terreno.

## 8. MVP (v1.0) e próximas versões

### v1.0 (MVP)
- Onboarding com quiz curto, que gera o 1º mural e a 1ª meta.
- Murais por área da vida, com fotos próprias e biblioteca curada.
- Metas → etapas → ações diárias e checklist, com progresso visível no mural.
- Lembretes e Vision Moments.
- Widgets: inicial (pequeno, médio, grande) e tela de bloqueio.
- Exportar wallpaper para o álbum "Vision Board", com guia passo a passo do Photo Shuffle.
- Revisão semanal guiada.
- IA premium: "transformar meta em plano" e geração de imagens com créditos.
- Assinatura (StoreKit) com teste grátis, restaurar compras e termos claros.
- Sincronização por iCloud; uso **sem cadastro**.
- EN/PT/ES, com escolha manual do idioma.
- Telas de consentimento de IA, privacidade, termos, acessibilidade (VoiceOver, Dynamic Type) e suporte por e-mail.

### v1.1
- Revisão mensal e trimestral com IA adaptativa.
- Pacotes avulsos de créditos.
- Mais templates.
- Rotação de várias fotos por meta.

### v2
- App de Mac de verdade, com papel de parede da mesa e widgets de Mac.
- Atalho para trocar o wallpaper.
- Compartilhamento de murais.
- Android, se os números justificarem.

---

## 9. Arquitetura: nativo (A) × Expo (B)

| Critério | A — Swift/SwiftUI nativo | B — React Native + Expo |
|---|---|---|
| Widgets (centrais no produto) | WidgetKit completo | `expo-widgets` estável desde o SDK 56, mas com runtime limitado (sem estado nem async); Swift como saída para o resto |
| iPad | Ótimo | Bom |
| **Mac** | App real (SwiftUI/Catalyst) e pode trocar o papel de parede | Fraco: na prática só "Designed for iPad" |
| **Sincronização sem cadastro** | **CloudKit grátis**, sem login, integrado ao SwiftData | CloudKit sem biblioteca mantida; cairia em Supabase/Firebase com conta anônima e custo de armazenamento |
| Fotos e álbum para o Photo Shuffle | PhotoKit direto | `expo-media-library` (precisa testar a permissão de criar álbum) |
| Assinatura | StoreKit 2 nativo | RevenueCat (bom) |
| Android no futuro | Reescrever a interface | Reaproveita a maior parte |
| **Desenvolver no Windows** | **Não compila nem roda.** Todo build e teste precisa de macOS e Xcode | Builds na nuvem (EAS) e instalação no iPhone físico a partir do Windows |
| Revisão da Apple, desempenho, acabamento | Melhor | Bom |

### Recomendação: **A (nativo)**, com uma condição

O produto é Apple-first, sem Android previsto, e as apostas de diferenciação favorecem o nativo:
- widgets na tela de bloqueio;
- fluxo de fotos e álbum;
- iCloud sem cadastro (que é a sua preferência);
- Mac no roteiro.

A condição é **ter um Mac no ciclo diário**. Sem compilar, eu (Claude) escrevo código às cegas, e isso gera retrabalho. Opções:
1. **Comprar um Mac mini ou MacBook Air** (a partir de ~US$ 599 / R$ 5–7 mil). Eu rodo o Claude Code nele, ou acesso por SSH a partir do Windows. **É a melhor opção.**
2. **Mac alugado na nuvem** (MacinCloud e similares, ~US$ 30–50/mês). Fica mais lento de operar.
3. **Mac do seu namorado como máquina de build.** Depende da disponibilidade dele.

**Se nenhuma dessas for viável agora, a escolha passa a ser B.** Funciona, mas com estas consequências:
- Mac só como app de iPad;
- sincronização via Supabase com conta anônima (ainda sem cadastro visível);
- módulos Swift compilados só na nuvem, mais lentos de depurar.

Em qualquer das duas, o projeto vai para o GitHub privado com toda a documentação exigida.

> **Decisão (09/12/2026): opção 3, o Mac do namorado.** Arquitetura A (nativa) confirmada nesse ponto. O ciclo de trabalho é:
> 1. Escrevo o código no Windows e envio para o GitHub.
> 2. O build e os testes rodam no Mac dele.
>
> Duas medidas reduzem a dependência da agenda dele:
> - **Acesso remoto.** Tailscale + SSH no Mac dele, para eu rodar `xcodebuild` e os testes direto do Windows enquanto o Mac estiver ligado.
> - **Build automático.** Um build e testes automáticos a cada envio para o GitHub, usando máquinas Mac do GitHub Actions. Num repositório privado, o minuto de Mac é cobrado com multiplicador, então isso fica só para checagens curtas.
>
> Simulador, Xcode Previews, compras em sandbox, VoiceOver e instalação no iPhone continuam exigindo o Mac.

### Backend (nas duas opções)
Um backend mínimo **só para a IA**: uma função serverless que guarda as chaves e aplica limites e créditos por usuário. Os dados do usuário ficam no aparelho e no iCloud dele (na A) e não no nosso servidor, o que reduz custo, risco e trabalho de LGPD.

## 10. Monetização recomendada

**Modelo:** freemium com núcleo gratuito utilizável e paywall **logo após o onboarding** (dispensável), com teste de 7 dias no plano anual.

| | Grátis | Premium |
|---|---|---|
| Murais | 1 | Ilimitados |
| Metas | Até 3 | Ilimitadas |
| Ações, lembretes, widget básico, exportar wallpaper e Photo Shuffle, iCloud | ✔ | ✔ |
| Widgets avançados e temas | — | ✔ |
| IA: plano a partir da meta | 1 vez | ✔ (uso justo) |
| IA: imagens | 3 no início | ~30 créditos/mês |
| Revisões guiadas com IA | — | ✔ |

**Preço inicial** (a ser testado):

| Mercado | Anual | Mensal |
|---|---|---|
| EUA | US$ 39,99 (teste de 7 dias) | US$ 7,99 |
| Brasil | R$ 129,90 | R$ 24,90 |

O preço anual está alinhado à mediana de Saúde e Fitness e ao preço dos concorrentes no Brasil, de R$ 79,90 a 299,90/ano. **Plano semanal fica fora**: ele queima a confiança do usuário, e a receita da categoria vem do anual. Um plano **vitalício** pode ser testado depois, porque é pedido recorrente nas avaliações.

**Comissão da Apple:** 15% pelo Small Business Program. No Brasil, depois do acordo com o CADE, a compra dentro do app paga 10% + 5% para pequenas empresas. **No v1, só compra dentro do app.** Links de pagamento externo variam por país e complicam a revisão da Apple.

## 11. IA: provedores e custos

Preços lidos em 09/12/2026; confirmar antes de contratar.

- **Imagens:** de US$ 0,015 a 0,05 por imagem nos bons modelos (Google Gemini Image, OpenAI gpt-image em qualidade baixa ou média, FLUX). Fazer um teste de qualidade com 2 ou 3 provedores no início do desenvolvimento.
  - **Evitar a FLUX/BFL direta:** os termos permitem treinar com os dados enviados, salvo pedido de exclusão.
  - **Google:** só no plano pago, porque o gratuito treina com os dados. Atenção também a uma cláusula que veda serviços "provavelmente acessados por menores de 18", a cruzar com a classificação etária.
- **Texto (planos, revisões, frases):** os modelos baratos (Claude Haiku, Gemini Flash-Lite, gpt-mini) custam **menos de US$ 0,15 por usuário ativo por mês**. Não é aqui que mora o custo.
- **Conta por assinante:** com US$ 7,99/mês, sobram ~US$ 6,80 depois da Apple. Reservando ~25% para IA, cabem ~40 imagens/mês com folga. Usar **30 créditos** para cobrir as regenerações (2 a 3 tentativas por imagem aproveitada).
- **Moderação:** filtrar o pedido e a imagem gerada (há moderação gratuita da OpenAI), bloquear nomes de celebridades e personagens, e ter botão "denunciar imagem" (regra 1.2 da Apple).

## 12. Requisitos da Apple e riscos de rejeição (estado em 09/12/2026)

Esses itens vão virar o APPLE_COMPLIANCE.md.

**Diretrizes (atualizadas em 16/10/2026):**
- **5.1.2(i):** consentimento explícito antes de enviar qualquer dado pessoal (meta, foto, texto) para IA de terceiros. É uma tela própria, além da política de privacidade.
- **5.1.1(v):** o app funciona sem conta; se um dia houver conta, a exclusão é feita dentro do app.
- **4.8:** só se aplica se houver login social. Na A não há login, então não se aplica.
- **3.1.1 e 3.1.2:** créditos e premium só por compra dentro do app. A assinatura vale em todos os aparelhos do usuário. Preço, teste grátis e renovação aparecem antes de assinar, com "restaurar compras".
- **1.2:** apps de criação com IA são tratados como conteúdo gerado por usuário. Exigem filtro, botão de denúncia e contato publicado.
- **2.5.19 (nova):** proíbe funções ocultas ou não documentadas.
- **4.3:** a categoria é "saturada". A revisão pode recusar app genérico, então o diferencial precisa estar evidente.

**Requisitos técnicos e de cadastro:**
- **SDK:** compilar com Xcode 26 / SDK do iOS 26 (obrigatório desde 28/04/2026). Um prazo do Xcode 27 deve vir por volta de abril de 2027.
- **Classificação etária:** responder o questionário novo (faixas de 13+, 16+ e 18+). A geração de imagens por IA tende a elevar a faixa.
- **Privacy Manifest:** do app e dos SDKs. No B, o Hermes, motor do React Native, consta na lista da Apple.
- **Selo de privacidade:** o "App Privacy" do App Store Connect precisa bater com a política de privacidade.
- **UE (Espanha):** declarar o status de *trader* (DSA). Isso publica endereço e telefone de contato na loja, o que é relevante se a conta for em nome de pessoa física.

**Só se valida no Mac ou num iPhone real:** build pelo Xcode, compras no sandbox, VoiceOver, desempenho dos widgets e permissão de criar álbum.

## 13. Custos estimados

| Item | Valor |
|---|---|
| Apple Developer Program | US$ 99/ano |
| Mac (opção A) | ~US$ 599+ (compra) ou ~US$ 30–50/mês (nuvem) |
| Função serverless para a IA | ~US$ 0–25/mês no início |
| IA | ~US$ 1–1,50 por assinante/mês no limite de créditos; usuários grátis custam centavos |
| RevenueCat (opcional na A, recomendado na B) | Grátis até ~US$ 2,5 mil/mês de receita |
| Domínio + página de política de privacidade e suporte | ~US$ 15–30/ano |
| Expo EAS (só na B) | Plano gratuito, ou a partir de ~US$ 19/mês |
| Marketing de lançamento (criadores de conteúdo) | A definir; o Brasil é bem mais barato |

## 14. Cronograma sugerido

| Período | Etapa |
|---|---|
| Dez/2026 | Aprovar esta pesquisa → receber e analisar as skills → montar repositório e documentação |
| Jan/2027 (opcional, aproveitando o pico) | Página de lista de espera + alguns vídeos curtos para testar a mensagem antes do app existir. Custo baixo e valida o posicionamento |
| Jan–abr/2027 | Desenvolvimento do MVP + TestFlight com 20 a 50 testadores |
| Mai/2027 | Lançamento 1.0 (EUA + Brasil) para aprender e ajustar preço e onboarding |
| Set–nov/2027 | v1.1 (IA adaptativa, revisões mensais) + espanhol pronto |
| Dez/2027–jan/2028 | Campanha principal no pico sazonal |

## 15. Principais riscos

1. **Nicho pequeno e sazonal.** O produto precisa reter de fevereiro a novembro. Mitigação: plano, ações e revisões como núcleo.
2. **Cancelamento alto em apps com IA.** Mitigação: IA como acelerador, não como o produto.
3. **Recusa por 4.3 (categoria saturada).** Mitigação: diferencial visível nas capturas de tela e na primeira experiência.
4. **Desenvolver sem Mac (opção A).** Mitigação: decidir já como o Mac entra no ciclo.
5. **Imagens de pessoas reais.** Mitigação: fora do v1.

## 16. Decisões que preciso de você

1. Aprovar **posicionamento e MVP** (seções 6 a 8).
2. ~~**Arquitetura:** A com qual Mac?~~ **Decidido em 09/12/2026: A (nativa), com o Mac do namorado.**
3. Aprovar o **modelo e os preços iniciais** (seção 10).
4. Fazer ou não o **teste de mensagem em jan/2027** (lista de espera).

---

## Fontes principais

- **App Store (US/BR):**
  - Perfectly Happy: https://apps.apple.com/us/app/id1486165358
  - Sovereign: https://apps.apple.com/us/app/id1668760976
  - Hero21: https://apps.apple.com/us/app/id1609921022
  - Olga Iunakova: https://apps.apple.com/us/app/id1155742410
  - Dreamer: https://apps.apple.com/us/app/id1489645071
  - Horizons: https://apps.apple.com/us/app/id1594714973
  - Uinside: https://apps.apple.com/us/app/id1602958926
  - I am: https://apps.apple.com/us/app/id874656917
  - Finch: https://apps.apple.com/us/app/id1528595748
  - Structured: https://apps.apple.com/us/app/id1499198946
- **Estimativas de downloads e receita:**
  - https://appgoblin.info/apps/1489645071
  - https://adapty.io/paywall-library/vision-board-perfectly-happy/
  - https://sensortower.com/blog/2025-q4-unified-top-5-health-and-fitness-units-us-600af518241bc16eb8dce802
- **Google Trends:** https://trends.google.com/trends/explore?q=vision%20board
- **Assinaturas:**
  - https://www.revenuecat.com/state-of-subscription-apps-2026/
  - https://adapty.io/blog/mobile-app-monetization-2026/
  - https://adapty.io/state-of-paywalls-2026/
- **Aquisição:**
  - https://superwall.com/blog/copy-this-strategy-itll-blow-up-your-app
  - https://appfigures.com/resources/insights/20220114?f=5
- **Apple:**
  - https://developer.apple.com/app-store/review/guidelines/
  - https://developer.apple.com/support/upcoming-requirements/
  - https://developer.apple.com/support/third-party-SDK-requirements/
  - https://support.apple.com/102638 (Photo Shuffle)
  - https://www.apple.com/br/newsroom/2026/06/apple-announces-changes-to-ios-in-brazil/
- **Expo:**
  - https://docs.expo.dev/versions/latest/sdk/widgets/
  - https://docs.expo.dev/guides/in-app-purchases/
  - https://docs.expo.dev/develop/development-builds/create-a-build/
- **Preços de IA:**
  - https://developers.openai.com/api/docs/pricing
  - https://aistudio.google.com/docs/pricing
  - https://bfl.ai/pricing
  - https://bfl.ai/legal/flux-api-service-terms
  - https://platform.claude.com/docs/en/about-claude/pricing
