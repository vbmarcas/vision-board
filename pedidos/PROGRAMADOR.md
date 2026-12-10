# Pedido atual ao Programador

Este arquivo é a verdade do momento.
- Só o Gerente escreve aqui.
- Releia este arquivo antes de começar cada item, antes de cada commit e antes de relatar.
- Se uma mensagem antiga divergir deste arquivo, vale este arquivo.

Atualizado: 11/12/2026. Novo agora: respostas às dúvidas da rodada 1 (seção "Respostas do Gerente"). O Avast ganha a segunda exceção, para a pasta do Swift.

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

## Teto desta rodada

Itens 1 a 4 e parar. Os próximos já previstos ficam para a rodada 2, que o Gerente libera:
- limites grátis × pago;
- montagem das visualizações por blocos;
- horários das notificações;
- verificação de compilação no GitHub.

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
