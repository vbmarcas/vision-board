# LumeaCore

Pacote Swift com as **regras do app Lumea**, sem telas. Usa só `Foundation`, então compila e é testado no Windows (decisão 6). As telas, widgets, fotos e assinatura ficam no projeto do Xcode, no Mac, e usam este pacote.

O que tem aqui:
- `AppIdentity`: o nome do app num lugar só (decisão 28).
- Modelo de dados: áreas da vida, sonho → meta → plano de ação, ações pontuais e recorrentes, foco do mês e mural.
- `DailyBoardEngine`: escolhe o mural do dia (determinístico e sem repetir em 7 dias), guarda a escolha no `DailyBoardLog` para o mural de hoje ficar fixo (app e widget leem o mesmo registro) e diz quando é hora de gerar murais novos.
- `BoardAssembler`: monta um mural novo a partir das metas, do foco do mês e do catálogo de fotos.
- `NewGoalBoardsPlanner`: a regra da folha "Gerar murais com esta meta?".
- `Entitlements` e `Plan`: limites do plano grátis × pago (decisão 29).
- `VisualizationAssembler`: monta as visualizações juntando blocos de áudio (decisão 17).
- `NotificationPlanner`: horários e conteúdo das notificações dos próximos 7 dias (só o cálculo; quem agenda é o app).

## Rodar os testes no Windows

Dentro desta pasta (`Core/`), sempre pelo atalho, que carrega o Visual Studio, o SDK e põe os temporários em `.tmp/` (pasta liberada no antivírus):

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ..\ferramentas\swift.ps1 test
```

Para só compilar, troque `test` por `build`. No Mac, basta `swift test` nesta pasta.

## No GitHub

A cada push na `main` que muda `Core/` ou `.github/`, `.github/workflows/core-tests.yml` roda `swift test` num Mac (limite de 15 min). Também dá para disparar à mão na aba Actions.
