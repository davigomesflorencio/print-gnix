![Print GNIX](docs/banner.png)

# Print GNIX

App para macOS que cria screenshots bonitos: coloca a imagem num mockup de MacBook (ou numa moldura simples) com fundo em gradiente, bordas arredondadas, sombra e luz. Exporta PNG 3840×2400 ou copia para a área de transferência.

## Uso
- Imagem: escolher do Mac, escolher do Fotos ou arrastar um arquivo para a janela.
- Moldura: **MacBook** (usa `Resources/mockup.png`) ou **Simples**.
- Fundo: duas cores, ângulo e presets. Luz: intensidade, tamanho e posição.

## Exemplos
Gerados pelo próprio app a partir de uma imagem de exemplo.

| MacBook | Janela no papel de parede |
|---|---|
| ![MacBook](docs/prints/macbook.png) | ![Papel de parede](docs/prints/papel-de-parede.png) |
| **Moldura simples** | **Imagem de fundo com desfoque** |
| ![Simples](docs/prints/simples.png) | ![Fundo com imagem](docs/prints/fundo-imagem.png) |

## Requisitos
macOS 14+, Xcode, [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`).

## Rodar
- **Xcode:** `open PrintMac.xcodeproj`, esquema **PrintMac**, destino **My Mac**, ⌘R.
- **Terminal:** `./build.sh` gera `PrintMac.app` (via SwiftPM).

Depois de editar `project.yml`, rode `xcodegen generate` para refazer o `.xcodeproj`.

## Gerar o DMG
```sh
./make-dmg.sh
```
Cria `Print GNIX.dmg`. Ele funciona no seu Mac; em outros, o Gatekeeper avisa "desenvolvedor não identificado".
Para distribuir sem aviso é preciso um certificado **Developer ID Application** (Apple Developer Program), assinar o app e notarizar:

```sh
codesign --deep --force --options runtime --sign "Developer ID Application: NOME (TEAMID)" "Print GNIX.app"
xcrun notarytool submit "Print GNIX.dmg" --keychain-profile "perfil" --wait
xcrun stapler staple "Print GNIX.dmg"
```

## Estrutura
- `Sources/PrintMac/App.swift`: app, modelo, cena de render e controles.
- `Sources/PrintMac/Resources/mockup.png`: mockup (tela transparente em 486,196, 2868×1768 de 3840×2400).
- `project.yml`: fonte do projeto Xcode (time `64PB76X7DX`, bundle ID `dev.gnix.print`).
