# Pacote de imagens do Lumea (decisões 43 e 44)

- `manifest.json`: a única lista das fotos. Cada item tem `id`, `area`, `subtema`, `arquivo`, `fonte`, `autor`,
  `pagina`, `licenca` e `numeroNoPiloto`. Área nova é só acrescentar fotos e itens: o código não muda.
- Campos que só algumas fotos têm (rodada 8b):
  - `lugar`: o lugar reconhecível na foto, com um id de `conteudo/biblioteca/lugares.json` (`japao`, `paris`), ou `neve` e
    `aurora`. Foto com lugar nunca entra na meta de outro destino. Foto de lugar sem este campo entra em qualquer viagem.
  - `tambem`: outros subtemas em que a foto serve (a estrada é `finances.freedom` e também `finances.car`).
- Quais fotos cada meta usa está em `Core/Sources/LumeaCore/FotosDaMeta.swift` e nos `subtemas` das receitas.
- As fotos são JPEG de até 1600 px, sem metadados. Quem confere e sobe as fotos é o Gerente.
- O app lê a pasta inteira como `Imagens/` (App/project.yml). Sem o manifest, os murais ficam com os gradientes.
