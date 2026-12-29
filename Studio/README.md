# DonPachi Studio 0.3

Menu independente para **DonPachi** em Apple Silicon com macOS 13 ou posterior. Requer a aplicação `DonPachi.app` já instalada. O menu inclui ilustrações desenhadas em Swift e abre apenas este jogo.

## Como jogar

1. Abre **DonPachi Studio**. Se aparecer **Localizar**, escolhe a aplicação do jogo. Podes mudar a localização no menu **…**.
2. Usa as setas, o direcional ou as teclas **1**, **2** e **3** para escolher o perfil.
3. Carrega em **Jogar**, **Return** ou **A**. Podes jogar logo durante a entrada. **Retomar** volta à partida em curso. Para aplicar outro perfil, fecha o jogo primeiro.

| Tecla | Perfil | Efeito |
| --- | --- | --- |
| 1 | Resposta rápida | Apresentação direta |
| 2 | Arcade | Temporização da máquina original |
| 3 | Escala 2× | Janela  ·  Escala dupla |

**Menu original** abre o jogo sem parâmetros. **Gravações** mostra a pasta existente no Finder. As atualizações continuam a ser geridas pelo jogo. Este menu mantém preferências próprias e importa uma vez as escolhas aplicáveis da versão 0.1.

## Pixel art

A nave vermelha sobrevoa uma base costeira entre esquadrilhas e rajadas de projéteis. O menu desenha cada cena numa grelha de 320 × 114 píxeis e amplia a imagem sem suavização. O título, o botão **Jogar** e o ícone do Dock usam a mesma linguagem gráfica. O desenho é próprio e dispensa ficheiros do jogo.

A mudança é exclusiva do menu. Os perfis, as gravações e a imagem durante o jogo mantêm-se.

## Movimento

A entrada dura 0,96 s e a transição de perfil dura 0,34 s. Usa **Espaço** ou o botão de pausa para parar a animação. O menu respeita **Reduzir movimento** do macOS e suspende o temporizador quando a janela fica oculta ou inativa. Durante as transições pede 60 atualizações por segundo e em repouso pede 24. O ritmo do jogo é independente.

## Compilação e testes

A partir da raiz do projeto, com as ferramentas do Xcode e uma pasta de destino nova, executa

```sh
bash Studio/build.sh
swiftc -O Studio/Pixel.swift Studio/Scene.swift Studio/tests/Scenes.swift -o build/check-scene
build/check-scene
bash Studio/tests/handoff.sh
"build/DonPachi Studio.app/Contents/MacOS/Studio" --check
"build/DonPachi Studio.app/Contents/MacOS/Studio" --render /tmp/studio-cave-preview --frames
```

O teste da cena compara 480 pares de fotogramas e verifica a opacidade e o movimento. A assinatura local é ad hoc. A opção `--check` verifica o destino, os controlos e as transições sem mostrar a janela. O teste de abertura envia 5 combinações de argumentos a uma aplicação temporária sem ativá-la. A pré-visualização usa dados de exemplo e gera 72 imagens. O comando `node Studio/check.js` permite verificar o manifesto noutros sistemas.

## Engine checks

Run `bash macos/test_video.sh` from the checkout root with the pinned runtime initialized. The test works on temporary copies. It checks installation, upgrade and reapplication of the tile patch and builds the translation unit. On an M1 Pro, 100 rotation cases, 360 tail cases and ten synthetic compositions matched the references, including sanitizer runs. The median of five alternating batches fell from 38.155 to 24.449 ms for 2,000 rotations and from 48.230 to 40.552 ms for 80 four-plane compositions at 1280 × 960. These are isolated CPU workloads. The installed game still uses its own renderer.
