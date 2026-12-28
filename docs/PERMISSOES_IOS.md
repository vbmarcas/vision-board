# Acessos que o app pede no iPhone

Data: 10/12/2026. Feito por Claude (Gerente).

> **28/12/2026, rodada 9 (decisão 55).** O que mudou:
> - **Conta:** "Iniciar Sessão com a Apple" mostra a folha da própria Apple, sem pedir nome nem e-mail. O iCloud não pede permissão. As duas coisas são opcionais.
> - **Fotos:** o texto do aviso agora diz "Nós não recebemos as suas fotos". O de antes dizia que nada saía do iPhone, e com a conta uma cópia vai para o iCloud da pessoa.
> - **Microfone:** fora da 1.0 (decisão 46).

**Regra da Apple aprendida na skill:** antes de cada pedido de acesso, o app mostra uma tela própria explicando o ganho. O botão dessa tela diz só **"Continuar"** (nunca "Permitir"). Depois vem o aviso do iPhone.

**Regra nossa:** pedir cada acesso **na hora em que ele é usado**, e não tudo no primeiro minuto. A recusa nunca trava o app.

## O que o app precisa na versão 1.0

| Acesso | Para quê | Quando pedir | Se a pessoa recusar |
|---|---|---|---|
| **Fotos: adicionar e criar álbum** (leitura e gravação) | Salvar os murais num álbum do app. Esse álbum alimenta o **Photo Shuffle**, que troca a imagem da tela de bloqueio (decisão 14) | Quando ela toca em "Colocar na tela de bloqueio" | Ela ainda pode baixar ou compartilhar cada mural e montar o fundo à mão |
| **Notificações** | Lembrete diário com o mural, a ação do dia e a visualização (decisão 15) | Depois do onboarding, ao escolher o horário do lembrete | O app funciona sem lembrete. O ajuste fica em "Você" |
| **Microfone** | Gravar afirmações com a própria voz (decisão 17) | Ao tocar em "Gravar minha voz" | Ela usa as vozes prontas |

**Fotos:** criar um álbum exige o acesso de leitura e gravação. O acesso "só adicionar" dá erro ao criar álbum, segundo relatos de desenvolvedores; a Apple não documenta isso. Fontes: [fórum Apple 658114](https://developer.apple.com/forums/thread/658114), [doc PhotoKit](https://developer.apple.com/documentation/photokit/requesting-changes-to-the-photo-library.md).

- Por isso, **pedimos leitura e gravação** e explicamos que o app só mexe no álbum dele.
- **No aparelho, vamos testar** se o acesso "limitado" basta, porque ele é mais tranquilo para a pessoa.

## O que NÃO precisa de acesso

| Recurso | Por que não pede nada |
|---|---|
| Escolher fotos próprias para o mural | O seletor de fotos do sistema (PHPicker) mostra o rolo sem pedir permissão |
| Widgets da tela inicial e de bloqueio | Não pedem permissão. A pessoa adiciona pelo próprio iPhone |
| Salvar dados no iCloud da pessoa (sem login) | Usa a conta Apple já ligada no aparelho. Se ela não usa iCloud, os dados ficam só no aparelho |
| Assinatura (compra dentro do app) | A própria Apple cuida do pagamento |
| Áudio tocando com a tela bloqueada | É um recurso declarado pelo app, e não um pedido à pessoa |
| IA para montar murais e planos | É conexão com o nosso servidor. Não pede acesso, mas entra na **política de privacidade** e na **ficha de privacidade da loja** |
| Imagens do Unsplash | É conexão com a internet, sem pedido de acesso |

## O que NÃO vamos pedir (e por quê)

- **Rastreamento entre apps (ATT):** não vamos rastrear ninguém, então nem aparece o aviso "Permitir que o app rastreie". Isso é um ponto a favor na ficha da loja.
- **Localização, contatos, câmera, calendário:** sem uso na versão 1.0.
- **Apple Saúde** (passos e treinos para metas de saúde): ideia boa para a versão 1.1. Hoje fica no banco de ideias.

## Obrigações da loja ligadas a isso

- O texto de cada pedido (o que aparece no aviso do iPhone) precisa dizer o uso real em português e inglês. Isso fica com o Redator.
- O **arquivo de privacidade** que a Apple exige no app (PrivacyInfo) e a **ficha "Privacidade do app"** precisam bater com o que o app faz. Exemplo: "texto das metas enviado à IA, não ligado à identidade". Isso fica com o Programador e o Gerente.
- **Política de privacidade publicada** num site. Isso fica com o Web designer.

## A provar no aparelho (precisa do Mac e do iPhone)

1. Uma foto **nova** adicionada ao álbum entra no Photo Shuffle sem reconfigurar? Os relatos dizem que sim, mas por dedução: [MacRumors](https://www.macrumors.com/how-to/iphone-lock-screen-shuffle-between-photos-album/), [9to5Mac](https://9to5mac.com/2023/10/02/ios-17-1-photo-shuffle-album-feature/).
2. O acesso "limitado" a Fotos permite criar e atualizar o álbum do app?
