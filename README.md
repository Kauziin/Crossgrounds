# Crossgrounds

Crossgrounds é um hub de jogos em desenvolvimento no Roblox. No lobby, o jogador escolhe uma modalidade, organiza seu grupo e personaliza o perfil. Os modos de combate compartilham o Arsenal, onde é possível montar kits, comparar acessórios e inspecionar a arma em 3D.

## Jogos do hub

| Jogo | Estágio | Como se joga |
| --- | --- | --- |
| Conflito | Protótipo jogável | Duas equipes de até seis defendem a própria bandeira e tentam trazer a adversária para a base. Há bots para completar as equipes e uma área de treino. |
| Tiroteio (Gunfight) | Protótipo jogável | Combate rápido de pistolas em primeira pessoa para até 12 participantes, com reaparecimento e votação do próximo mapa. O identificador interno continua sendo `arena`. |
| Duels | Planejado | Duelos entre dois jogadores. |
| Get Out | Planejado | De dois a cinco jogadores em uma partida de fuga e perseguição. Os sobreviventes precisam ativar quatro computadores, resgatar aliados e escapar da Besta. |
| Tower Defense | Planejado | Construir torres para conter ondas de inimigos. A perspectiva do mapa está em estudo. |
| Tycoon | Conceito | Produzir recursos e expandir um negócio. O tema e a economia ainda estão em aberto. |
| Roguelike | Ideia em avaliação | Experimentar combinações de habilidades e melhorias a cada tentativa. |

Os três últimos aparecem em **No radar**. Os estágios refletem o [catálogo de jogos](src/ReplicatedStorage/Crossgrounds/GameCatalog.luau) e a [tela Jogar](src/StarterPlayer/StarterPlayerScripts/ModePresentation.luau). Não há datas de lançamento definidas aqui.

## Onde encontrar cada parte

- [Estado de desenvolvimento](ESTADO-DO-DESENVOLVIMENTO.md) registra as alterações, os testes e as pendências por versão.
- [Código compartilhado](src/ReplicatedStorage/Crossgrounds) reúne catálogos, regras de movimento, preferências e módulos usados pelo cliente e pelo servidor.
- [Cliente](src/StarterPlayer/StarterPlayerScripts) controla a interface, as entradas, a câmera e a apresentação das armas.
- [Servidor](src/ServerScriptService) administra partidas, perfis, equipamentos e regras de combate.
- [Arsenal para Blender](assets/blender/arsenal/README.md) contém os modelos OBJ separados, materiais e texturas. O [índice](assets/blender/arsenal/index.json) associa cada modelo ao identificador usado no jogo.
- [Testes](tests/README.md) explica como executar os casos locais em uma cópia de teste no Studio. As suítes ficam fora de `src`.

## Desenvolvimento no Studio

Confira o estado do lugar no Studio antes de sincronizar os scripts. Os arquivos Luau não incluem, por si só, todos os mapas, modelos e objetos da experiência. Para conferir os menus no PC, use a interface Neo em 1920 × 1080, escala de menu de 95% e texto de 120%.

A versão exibida no jogo vem de [VersionInfo](src/ReplicatedStorage/Crossgrounds/VersionInfo.luau). A numeração das publicações do Roblox é independente. Consulte as [regras do projeto](AGENTS.md) antes de alterar a versão.
