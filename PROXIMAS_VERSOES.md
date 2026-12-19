# Próximas versões e banco de ideias

Nada de uma versão começa antes de a anterior ir para a Apple.

## 1.0 (1º envio) — em definição na etapa 2
Estrutura em 4 abas: Vision Board · Metas · Visualizações · Perfil (decisão 12; docs/ESTRUTURA_DO_APP.md).
Proposta da pesquisa (PESQUISA_MERCADO.md §8), com as decisões de 10/12. **A lista final depende da aprovação da Vanessa.**
- Onboarding com quiz curto, que gera o 1º mural e a 1ª meta.
- Murais por área da vida: fotos da própria pessoa + pacote próprio de imagens (decisão 42).
- Metas: sonho → meta (90 dias ou anual) → plano de ação (hábitos e tarefas), aba "Hoje" e revisão semanal (decisão 16).
- Murais montados pela IA a partir das metas, com grupos de imagens por área e por fé (decisão 13).
- Imagens + afirmações trocando na tela: Photo Shuffle com imagens compostas e widget da tela inicial (decisão 14).
- Notificação que leva à visualização da área (decisão 15).
- Lembretes / Vision Moments.
- **Widgets da tela inicial e da tela de bloqueio** (decisão 8).
- **Visualizações em áudio por montagem de blocos** (decisões 9 e 17), com afirmações na voz da pessoa.
- Exportar o mural como papel de parede, com o guia do Photo Shuffle (conferir a licença das imagens).
- Revisão semanal guiada.
- Assinatura com teste grátis, restaurar compras e termos claros.
- iCloud, sem cadastro.
- PT/EN/ES.

## 1.1
- Revisão mensal e trimestral com IA adaptativa.
- Créditos avulsos.
- Mais modelos de mural.
- Várias fotos por meta.


## v2
- App de Mac de verdade.
- Atalho para trocar o papel de parede.
- Compartilhar murais.
- Android, se os números justificarem.

## Banco de ideias
- Visualização personalizada por IA (texto da meta + voz de IA), 1 por meta, no plano pago. Custo ~US$ 0,16–0,47 cada. Vanessa: "Talvez no futuro, se tiver, aí a gente avalia para incluir no pago." (decisão 17)
- Plano vitalício: testar depois (pedido frequente nas avaliações).
- Teste de mensagem com lista de espera em jan/2027 (PESQUISA_MERCADO.md §14).

## Adiado, com motivo
- Imagens de mural geradas por IA → substituídas por banco de imagens (decisão 11).
- Plano semanal → fora: queima confiança; a receita da categoria vem do anual.

- Busca de fotos do Unsplash dentro do app: depende da resposta do Unsplash ao e-mail de 12/12/2026 e de um servidor pequeno para guardar a chave (decisão 42).
- Login do Pinterest para puxar as fotos dos painéis da pessoa: fora. As regras para desenvolvedores do Pinterest (lidas em 14/12/2026) proíbem guardar o que vem da API ("you may not store any information accessed through [...] the API") e criar conteúdo novo a partir dos Pins ("Not create new content from Pins"), que é justamente o mural. Caminho: a pessoa baixa a imagem no Pinterest e escolhe no Lumea pela galeria.
- Editor de mural (trocar imagem, frase e ordem dentro de um mural): o botão "Editar" saiu na rodada 4e porque não havia editor (12/12/2026).

## 1.1 · Visualizações em áudio (decisão 46, 19/12/2026)

- A 1.0 sai sem a aba Ouvir. O código fica escondido atrás de uma chave, e os roteiros ficam guardados: `docs/copy/ROTEIRO_PILOTO_7MIN.md` e `_EN.md`, com as variantes das 10 áreas.
- **Voz:** já foram testados Kokoro, Qwen3-TTS (vozes descritas) e Chatterbox. Nenhum passou no ouvido da Vanessa: ela quer "a voz mais humana possível", sem custo.
  - Caminhos a retomar: as vozes neurais da Azure na cota grátis, que exige conta com cartão; uma locutora; a voz da própria Vanessa.
  - As amostras ficam em `.tmp/voz/`, fora do git.
