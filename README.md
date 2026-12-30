# Já Volto

Timer de foco para a barra de menus do Mac: fecha os apps que distraem durante a sessão e reabre no fim.

- **⌥⇧F** começa uma sessão de 25 minutos
- Fecha os apps da lista (padrão: Slack, Mail e Mensagens) e reabre só os que estavam abertos
- Avisa no fim da sessão e da pausa
- Registra as sessões de cada dia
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

[MIT](LICENSE)
