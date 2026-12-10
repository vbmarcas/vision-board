# Pedido atual ao Programador

Este arquivo é a verdade do momento.
- Só o Gerente escreve aqui.
- Releia este arquivo antes de começar cada item, antes de cada commit e antes de relatar.
- Se uma mensagem antiga divergir deste arquivo, vale este arquivo.

Atualizado: 11/12/2026. Novo agora: **rodada 2 liberada** (itens 5 a 8, no fim). A rodada 1 foi revisada pelo Gerente (71 testes) e está no GitHub.

## Contexto

- **App:** Lumea, nome de trabalho (decisão 28). É um app iOS nativo em Swift/SwiftUI com vision board, metas e visualizações em áudio.
- **Ler antes:**
  - `DECISOES.md` (todas as decisões; as mais novas mandam);
  - `docs/PRODUTO_OBJETIVO_E_MECANICA.md` (a mecânica);
  - `docs/ESTRUTURA_DO_APP.md`;
  - `docs/VISUALIZACOES_AUDIO_PLANO.md`;
  - a skill: `C:\Users\vanes\.claude\skills\app-do-zero\references\desenvolvimento.md` e `ios-nativo-mac.md`.
- **Onde se programa (decisão 6):**
  - As regras do app ficam num **pacote Swift que compila e é testado no Windows**.
  - Telas, widgets, fotos, assinatura e build são feitos no Mac, e **não fazem parte desta rodada**.

Dono: "Sim, pode", em resposta a: "Posso instalar o Swift agora e, depois do seu login no GitHub, abrir o Programador para começar a base?" (10/12/2026)

## Item 1 · Esqueleto do pacote `LumeaCore`

Construir:
- Pacote Swift em `Core/` (`Package.swift`, alvo `LumeaCore` e alvo de testes).
- Só `Foundation`: nada de SwiftUI, UIKit, PhotoKit nem bibliotecas de terceiros.
- Plataformas declaradas: iOS 17 e macOS 14. Precisa compilar também no Windows.
- O nome do app fica numa constante só (`AppIdentity.name = "Lumea"`), para trocar fácil (decisão 28).
- Um `Core/README.md` curto: o que é o pacote e como rodar os testes no Windows (`swift test`).

Pronto quando: `swift build` e `swift test` passam no Windows.
- **Rode o Swift sempre pelo atalho** `ferramentas\swift.ps1`, com `powershell -NoProfile -ExecutionPolicy Bypass -File ..\ferramentas\swift.ps1 test` dentro de `Core/`.
- O atalho carrega o Visual Studio e o SDKROOT e põe os temporários em `.tmp/`, a pasta que o Avast deixa passar.
- Se um teste travar sem erro, o Avast está segurando o executável: relate "travado em antivírus" em vez de insistir.

## Item 2 · Modelo de dados

Construir:
- **Áreas da vida** (decisão 29), com nomes em PT-BR e EN: Saúde e corpo · Finanças · Carreira · Amor · Família · Espiritualidade · Casa · Viagens · Desenvolvimento pessoal · Lazer.
- **Sonho → Meta → Plano de ação.** A meta tem: área, texto, ranking de prioridade e data-alvo opcional.
- **Ação pontual:** título, data opcional e feita/não feita.
- **Ação recorrente:**
  - frequência: diária, semanal ou mensal;
  - valor numérico opcional por ocorrência ("guardar R$ 500 por mês");
  - total-alvo opcional ("R$ 3.000"), com o progresso calculado.
- **Foco do mês:** uma área por mês.
- **Mural:**
  - layout de 4, 6 ou 9 fotos;
  - lista de referências de foto (só identificadores: as fotos não entram no pacote);
  - metas incluídas e afirmação;
  - data de criação e marcas de fixado e escondido.
- Tudo `Codable`, `Sendable` e `Equatable`.

Bordas:
- meta sem ação;
- ranking com empates;
- recorrente sem valor;
- total-alvo já atingido (o progresso para em 100%).

## Item 3 · Motor do mural do dia

Construir, conforme a §3 de `PRODUTO_OBJETIVO_E_MECANICA.md`:
- Escolha do mural do dia a partir da reserva de murais ativos:
  - sorteio com peso pelo ranking das metas do mural;
  - não repetir a mesma composição em 7 dias;
  - **determinístico por data**: a mesma reserva e a mesma data dão o mesmo mural. O widget e o app precisam concordar.
- Montagem de um mural novo: dado o conjunto de metas, o foco do mês, o layout e um catálogo de fotos por área (identificadores), escolher as fotos com a área do foco ocupando **cerca de metade**, e as outras áreas pelo peso do ranking.
- Regra de renovação: avisar "precisa gerar murais novos" a cada 14 dias desde a última geração, ou quando a reserva cair abaixo de 7 murais não vistos na semana.

Bordas:
- **reserva vazia:** devolve "sem mural" com o motivo, nunca trava;
- **1 meta só:** o mural do dia ainda muda;
- **foco do mês sem meta naquela área;**
- **catálogo com menos fotos que o layout pede.**

## Item 4 · Meta nova → murais

Construir a regra por trás da folha "Gerar murais com esta meta?" (§4 do documento de mecânica):
- **Gerar 3 murais:** 3 murais novos que incluem a meta nova junto com as atuais.
- **Incluir nos murais atuais:** troca parte das fotos dos murais não fixados por fotos da área da meta nova.
- **Agora não:** nada muda.

Prova e relato dos itens 1 a 4:
- Testes automáticos de cada regra e de cada borda acima. O teste do motor do dia prova a ausência de repetição em 7 dias e a proporção de cerca de 50% do foco, numa simulação de 60 dias.
- Rodar `swift test` no Windows e colar o resumo no relato.
- O que só o Mac ou o aparelho prova vai para a lista "só no aparelho".
- Commit em português, com uma linha por item. **Não fazer push:** o Gerente revisa e sobe.
- Resposta: "feito" / "travado em X" / "parei em {N}%: falta X".

## Respostas do Gerente (11/12/2026)

1. **Renovação:** vale a leitura "nunca vistos desde a última geração". O aviso dispara quando:
   - fizer 14 dias desde a última geração; ou
   - sobrarem menos de 3 murais ativos que ainda não apareceram como mural do dia desde essa geração.
   - Leitura do Gerente, PROVISÓRIA: o número 3 evita aviso logo no começo.
2. **Mural do dia estável:**
   - Depois que o dia começa, o mural de hoje fica **fixo**: guarde a escolha do dia (data → mural).
   - Apagar, esconder ou reordenar só muda a escolha de amanhã. Se o mural de hoje for apagado ou escondido, escolha outro na hora.
   - O widget e o app leem a mesma escolha guardada.
3. **Foco do mês sem meta na área:** ok, a área continua com metade das fotos, vindas do catálogo da área.
4. **Catálogo com poucas fotos:** ok como está (9 → 6 → 4, e "sem mural" com o motivo abaixo de 4).
5. **Meta nova:** ok, fica com 1/4 das fotos.
6. **Mural fixado:** ok, só fica protegido das trocas, sem peso extra.
7. **Ação recorrente:** acrescente **"vezes por período"**, para casos como "treinar 3x por semana".
   - O padrão é 1.
   - Cada marcação conta até completar as vezes do período.
   - Marcar além do alvo não soma.

## Rodada 2 (liberada em 11/12/2026)

Dono: "Pode seguir" (11/12/2026), em resposta a: "Libero a rodada 2 para o Programador e começo os esboços das telas?"

### Item 5 · Limites grátis × pago (decisão 29)

Construir uma regra pura que, dado o plano (grátis ou pago) e os dados da pessoa, responde: pode criar mural? pode criar meta? esta visualização está liberada?
- **Grátis:** 1 mural, 3 metas, widgets, Photo Shuffle e 2 visualizações por área (as 2 primeiras do catálogo de cada área). Murais prontos pela IA e revisões guiadas ficam bloqueados.
- **Pago:** tudo ilimitado.

Bordas:
- **Assinatura que acaba (pago → grátis):**
  - nada é apagado;
  - todas as metas continuam visíveis e editáveis;
  - só a criação de metas novas fica bloqueada enquanto houver 3 ou mais;
  - dos murais, só 1 continua na troca do dia: o fixado ou, se não houver, o mais recente; os outros ficam guardados e voltam ao assinar de novo.
  - Leitura do Gerente, PROVISÓRIA.
- **Período grátis de 7 dias:** conta como pago.
- **Sem informação do plano**, por exemplo sem internet ao abrir: use o último plano conhecido. Se nunca houve um, é grátis.

### Item 6 · Montagem das visualizações por blocos (decisão 17 e `docs/VISUALIZACOES_AUDIO_PLANO.md` §3)

Construir:
- **Catálogo de blocos:**
  - tipos: abertura, respiração, relaxamento, cena da área, encontro com o eu do futuro, afirmações, contraste mental (obstáculo + plano), gratidão e retorno;
  - cada bloco tem área (ou "qualquer"), momento (manhã, noite ou qualquer), idioma, duração em segundos e identificador do arquivo.
  - Por enquanto, use um catálogo de exemplo em JSON dentro dos testes. Os áudios reais ainda não existem.
- **Montador:** dado a área (ou um tema geral: ansiedade, poder pessoal, gratidão, sono, confiança, prosperidade), a duração (3, 7 ou 12 minutos), o momento do dia e o idioma, devolve a sequência de blocos.
  - Ordem fixa: abertura → respiração → (relaxamento) → cena → (eu do futuro) → afirmações → contraste mental → gratidão → retorno.
  - Os blocos entre parênteses entram conforme o tempo.
  - A soma fica a até 10% da duração pedida.
- **Variação:** com a mesma escolha em dias diferentes, os blocos variam quando há alternativas (semente do dia, como no mural).
- **Afirmações na voz da pessoa:** se ela gravou, a gravação entra no lugar das afirmações prontas. O identificador da gravação vem de fora.
- **Linguagem:** neutra e espiritualista (decisão 26). As três linguagens de fé caem.

Bordas:
- falta de bloco para a área: usa a cena "qualquer";
- duração impossível com o catálogo: devolve a mais próxima e avisa;
- idioma sem blocos: usa o inglês.

### Item 7 · Horários e conteúdo das notificações (decisões 15 e 29)

Construir só o cálculo, sem agendar nada no sistema (isso é do Mac):
- **Horários:** de 0 a 3 por dia, com padrão de 1 de manhã. A pessoa escolhe os horários.
  - Horário de silêncio: nada entre 22h e 7h, salvo escolha dela.
  - Calcule os próximos 7 dias (o iPhone limita os agendamentos).
- **Conteúdo de cada uma:** o mural do dia, mais o convite para a visualização da área daquele mural. Use o motor do dia: o mural da notificação é o mesmo do app.
- **No dia 1 de cada mês:** a da manhã vira "Qual o foco deste mês?".
- **Textos:** PT-BR e EN, marcados PROVISÓRIO no código. O Redator revisa depois.

### Item 8 · Verificação automática no GitHub

- Crie `.github/workflows/core-tests.yml`, que roda o `swift test` do `Core/` num **Mac** (`macos-latest`).
- Ele roda a cada push na `main` e pode ser disparado à mão.
- O tempo de Mac custa 10 vezes mais nos minutos grátis, então:
  - limite de tempo de 15 minutos;
  - cancele a execução anterior se vier um push novo.
- Não use segredo nenhum. O teste não precisa.
- Você não faz push, então não roda: o Gerente sobe e confere a primeira execução.

### Prova e relato da rodada 2
- Testes para cada regra e borda acima. No item 6, teste as 3 durações × manhã e noite, com a soma dentro de 10%.
- Rode `swift test` no Windows e cole o resumo.
- Um commit por item, sem push.
- Resposta: "feito" / "travado em X" / "parei em N%: falta X", com a lista "só no aparelho" e as dúvidas.

## Teto desta rodada

Itens 5 a 8 e parar.

## Rodada 2b · Respostas do Gerente (11/12/2026)

A rodada 2 foi revisada: 104 testes passaram do lado do Gerente, e o código está no GitHub.
1. **Murais no grátis:** ok. O limite de 1 conta os guardados e os escondidos.
2. **"2 visualizações por área":** ok. Cada tema geral conta como uma área, e a ordem é a do catálogo.
3. **Duração:** **mude.** Escolha a soma **mais próxima** da duração pedida. A variação entre os dias vem só da troca de blocos de duração parecida. A tolerância de 10% continua como limite.
4. **Dia 1:** ok, vale a primeira notificação do dia.
5. **Assunto do convite:** ok.
6. **Recalcular a cada abertura:** ok.
7. **Workflow:** **ponha o filtro.** Ele só roda quando mudar `Core/**` ou `.github/**`. O disparo à mão continua.

Construir: os itens 3 e 7 acima, com teste no item 3. Um commit por item, sem push. Teto: só isso.

## Não mexer (espera o dono)

- Telas, cores, fontes e textos de interface: esperam os esboços aprovados (etapa 3).
- IA, servidor e chaves: nada de chave de API no repositório; as chaves ficam no servidor.
- Push: o repositório privado existe (github.com/vbmarcas/vision-board), mas quem faz push é o Gerente, depois de revisar.
- `docs/`, `DECISOES.md` e `DIARIO.md`: são do Gerente.

## Esperando o dono

1. Esboços das telas do 1º envio.

## Vale sempre

- Nunca fazer pergunta na tela: dúvida vai no relato.
- Nunca colocar senha, token, chave, certificado ou dado pessoal no repositório (decisão 4).
- Toda frase nova sai em PT-BR e EN.
- Linguagem neutra e espiritualista, sem religião (decisão 26).
- Nada de contornar regra da Apple.
- Sem corte: se um item travar, relatar "travado em X" em vez de entregar sem ele.
