# DonPachi Studio 0.4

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

## Comparar perfis

Escolhe um perfil e observa a mudança na animação antes de carregar em **Jogar**. Para comparar exatamente a mesma jogada ou posição, carrega em **Espaço** e alterna entre **1**, **2** e **3**. Em pausa ou com **Reduzir movimento**, a imagem muda de imediato. A animação é uma ilustração do menu e não inicia o jogo.

**Resposta rápida** mostra a cena aberta e respeita a temporização guardada. **Arcade** apresenta os sprites com um fotograma de atraso a 57,55 Hz, numa moldura vertical. **Escala 2×** ilustra uma janela com ampliação dupla. As molduras são do menu. No jogo, Arcade muda a temporização e Escala 2× muda o tamanho da janela. A demonstração consulta as opções de temporização, suavização, linhas e CRT em `donpachi.ini` sem o alterar. Não mede a latência do monitor.

## Pixel art

A nave vermelha sobrevoa uma base costeira entre esquadrilhas e rajadas de projéteis. A ilustração parte de uma grelha de 320 × 114 píxeis. O título, o botão **Jogar** e o ícone do Dock usam a mesma linguagem gráfica. O desenho é próprio e dispensa ficheiros do jogo.

A mudança é exclusiva do menu. Os perfis, as gravações e a imagem durante o jogo mantêm-se.

## Movimento

A entrada dura 0,96 s e a transição de perfil dura 0,34 s. Usa **Espaço** ou o botão de pausa para parar a animação. O menu respeita **Reduzir movimento** do macOS e suspende o temporizador quando a janela fica oculta ou inativa. A transição usa uma passagem diagonal a 60 atualizações por segundo. Depois, o ritmo da animação depende do perfil. O ritmo do jogo é independente.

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

O teste da cena compara 480 pares de fotogramas e verifica a opacidade e o movimento. A assinatura local é ad hoc. A opção `--check` verifica o destino, os controlos e as transições sem mostrar a janela. O teste de abertura envia 5 combinações de argumentos a uma aplicação temporária sem ativá-la. O teste também compara o campo visível dos três perfis em pausa e verifica uma transição interrompida. Com `--render`, usa `--profiles` para três imagens no mesmo instante, `--frames` para 72 imagens ou `--tour` para seis segundos a 30 imagens por segundo. A exportação usa dados de exemplo. O comando `node Studio/check.js` permite verificar o manifesto noutros sistemas.

## Engine checks

Run `bash macos/test_video.sh` from the checkout root with the pinned runtime initialized. The test works on temporary copies. It checks installation, upgrade and reapplication of the tile patch and builds the translation unit. On an M1 Pro, 100 rotation cases, 360 tail cases and ten synthetic compositions matched the references, including sanitizer runs. The median of five alternating batches fell from 38.155 to 24.449 ms for 2,000 rotations and from 48.230 to 40.552 ms for 80 four-plane compositions at 1280 × 960. These are isolated CPU workloads. The installed game still uses its own renderer.
