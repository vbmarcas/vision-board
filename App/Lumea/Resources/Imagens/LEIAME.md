# Pacote de imagens do Lumea (decisões 43 e 44)

- `manifest.json`: a única lista das fotos. Cada item tem `id`, `area`, `subtema`, `arquivo`, `fonte`, `autor`,
  `pagina`, `licenca` e `numeroNoPiloto`. Área nova é só acrescentar fotos e itens: o código não muda.
- As fotos são JPEG de 1600 px, sem metadados. Quem confere e sobe as fotos é o Gerente.
- O app lê a pasta inteira como `Imagens/` (App/project.yml). Sem o manifest, os murais ficam com os gradientes.
