# Já Volto

Timer de foco para a barra de menus do Mac: fecha os apps que distraem durante a sessão e reabre no fim.

- **⌥⇧F** começa uma sessão de 25 minutos, ou do tempo que você escolher (5 a 90)
- Anota no que você vai focar, com `#tags`, e soma o tempo por tag
- Fecha os apps da lista (padrão: Slack, Mail e Mensagens) e reabre só os que estavam abertos
- A placa na porta vira e mostra a hora da volta: "Já volto às 15:25"
- Plaquinha flutuante com os minutos que faltam, em qualquer canto da tela
- Avisa no fim da sessão, com sininho de porta de loja, e no fim da pausa
- Registra as sessões de cada dia em risquinhos
- Widget, botão na Central de Controle e ações no Atalhos

Na primeira sessão, mostra o que vai fechar e espera o OK.

## Instalar

Requer macOS 26+, Xcode e certificado `Apple Development`.

```sh
xcodebuild -project JaVolto.xcodeproj -scheme JaVolto -configuration Release -derivedDataPath build build
ditto "build/Build/Products/Release/Já Volto.app" "/Applications/Já Volto.app"
open "/Applications/Já Volto.app"
```

Para usar outro time de desenvolvimento, troque `DEVELOPMENT_TEAM` no projeto.

## Testar

```sh
xcodebuild -project JaVolto.xcodeproj -scheme JaVolto -derivedDataPath build test
```

## Estrutura

```
App/      # barra de menus, janela, atalho, notificações, fechar e reabrir apps
Core/     # FocusController: regras da sessão
Shared/   # dados, textos e visual usados pelo app e pelo widget
Widget/   # widget e botão da Central de Controle
Tests/    # testes de Core e Shared
Config/   # Info.plist e entitlements
```

## Licença

[MIT](LICENSE). A fonte [Knewave](Shared/Fonts), de Tyler Finck, usa a [SIL Open Font License](Shared/Fonts/Knewave-OFL.txt).
