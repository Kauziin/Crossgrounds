# Arena: revisão do layout e dos reaparecimentos

Aplicado em 21/11/2026 ao Crossgrounds (ALPHA), place 4375993208, e às fontes locais. Studio encerrado em Edit, sem publicação. Esta revisão cobre os 15 mapas elegíveis da Arena. Outpost permanece desabilitado; o seletor de equipes do CTF não foi substituído por esta política de Arena.

## Causas confirmadas

- **Matrix:** os 24 marcadores antigos se apoiavam nos volumes invisíveis `CLIP`, inclusive no teto sobre o cenário. Piso sob o centro do personagem e espaço livre eram insuficientes para provar que o ponto pertencia ao mapa. Os pontos reconstruídos estão abaixo desse teto, nas superfícies de circulação.
- **Neighborhood:** dois marcadores periféricos não tinham caminho no navmesh para a área principal. Foram retirados. A reconstrução também descartou candidatos isolados em outros trechos.
- **Nuketown, Sandtown e Trey Arching:** havia marcadores com apoio local, mas sem caminho até a referência de circulação examinada. A nova seleção de pontos exige caminho de ida e volta, além da validação geométrica.
- **Glacier:** o teste físico confirmou que os personagens subiam as escadas e ficavam presos sob o platô. As duas `UnionOperation` chamadas `GlacierTopIce` usavam `CollisionFidelity=Box`, produzindo um teto de colisão sobre as escadas. Alteradas para `PreciseConvexDecomposition`; as escadas e trusses originais foram preservados. A correção foi sincronizada nas duas peças do template, nas duas do original e nas duas do editor. Depois dela, os 48 pontos de ambos os níveis passaram na busca de ida e volta até uma única referência no nível inferior.
- **Seleção durante a partida:** o algoritmo anterior ainda escolhia o maior escore, com distância como benefício principal e variação aleatória pequena. Isso preservava uma preferência pelo extremo distante. O fallback também podia devolver um marcador sem repetir a validação.

## Pontos reconstruídos

Os limites de circulação estão em `ArenaSpawnLayout`, separados dos limites da decoração. A geração acontece explicitamente no Studio por `ArenaSpawnReview.Prepare(id)`, e não no início de um servidor ou a cada morte. Candidatos distribuídos nesses limites passam por verificação de piso, ocupação, corredores de saída e caminhos nativos de ida e volta. Os pontos finais ficam gravados nos templates.

| Mapa | Antes | Revisados |
|---|---:|---:|
| Shipment | 24 | 40 |
| Pátio / Courtyard | 13 | 56 |
| House | 18 | 10 |
| Factory | 15 | 32 |
| Assault | 19 | 64 |
| Beach / Praia | 26 | 48 |
| Crossroads | 22 | 64 |
| Dust | 17 | 64 |
| Sandtown | 14 | 56 |
| Trey Arching | 24 | 56 |
| Neighborhood | 21 | 64 |
| Glacier | 24 | 48 |
| Nuketown | 20 | 64 |
| Arena | 24 | 40 |
| Matrix | 24 | 48 |
| **Total elegível** | **305** | **754** |

House recebeu menos pontos porque as salas pequenas não comportaram os marcadores anteriores com corredores de saída seguros. Os três alvos de treino continuam reservando três pontos durante a rodada; a tabela mostra o conjunto preparado antes dessa reserva.

A validação específica de Arena recusa suporte invisível, água e apoio incompleto sob os quatro cantos do personagem. Uma superfície invisível só pode ser autorizada explicitamente com `SpawnSurface=true`. Os corredores são examinados com volume do personagem e apoio intermediário a cada três studs até 12 studs, evitando que um raio atravesse um vão e considere apenas o piso distante. São exigidas saídas em direções separadas por aproximadamente 90 graus.

Em execução, o carregador confere a versão da revisão, a posição aprovada, os limites do layout, as regiões autorais existentes e a geometria. Mover um marcador diretamente no template invalida a aprovação anterior. Na escolha do reaparecimento, o apoio e a ocupação são revalidados. Se nenhum ponto continuar válido, o personagem aguarda na área de preparação e tenta novamente; nenhum ponto rejeitado é usado como fallback.

## Escolha durante a partida

`ArenaSpawnSelector` separa segurança e variedade. Primeiro escolhe a melhor classe disponível de segurança; depois faz sorteio ponderado dentro dela. Não escolhe automaticamente o maior afastamento.

- Prefere cobertura e distância de segurança. A linha de visão considera duas alturas do corpo; a direção para a qual o rival olha aproxima o risco de nascer sob sua mira.
- Considera a posição atual e uma projeção curta de movimento do rival, de 0,6 s.
- O benefício da distância satura em 45 studs. Um ponto coberto lateral ou central continua competitivo com um ponto distante.
- Penaliza uso recente de uma área: até 24 studs do ponto, por 12 s.
- Reduz repetição perto do último spawn do próprio jogador e perto da sua morte recente: raio de 36 studs, com redução gradual em 18 s para a morte.
- Quando todos os pontos estão pressionados, usa a classe disponível de menor perigo. Distância abaixo de 10 studs tem a pior prioridade.

Jogadores vivos na preparação ou fora da Arena ativa não contam como inimigos para essa decisão. O histórico individual é removido ao sair do modo.

## Autoria e recuperação

Os templates e as cópias do editor foram sincronizados. Matrix foi acrescentado ao editor guardado, que agora contém 16 mapas e 778 marcadores contando os 24 de Outpost desabilitado. Foram atualizados também os 14 originais identificados em `Development.MapSources.Arena`; Pátio provém de outro importado, sem `SourceOffset`/original correspondente nesse diretório, e foi atualizado no template e no editor.

`ArenaSpawnEditor.Validate` e `Apply` agora verificam layout, saídas e caminhos para mapas revisados. A aprovação da posição é regravada ao salvar. Mapas desabilitados sem perfil de layout mantêm a validação anterior do editor. Após uma nova importação ou uma alteração da geometria, execute `ArenaSpawnReview.Prepare(id)` em Edit para reconstruir e revisar os pontos; alterar somente um atributo de aprovação não executa a verificação de caminhos.

`ArenaSpawnReview.RepairTraversal('glacier')` reaplica de forma idempotente a correção das duas tampas de gelo e de suas cópias autorais. `Prepare('glacier')` também chama essa correção antes de revisar o mapa.

Backups no Studio: `Development.Revisions.ArenaSpawnLayoutBaseline_20261121`, revisões por mapa em `Development.Revisions.Maps` e `GlacierIceCollision_20261121`. Fontes anteriores externas em `Crossgrounds/artifacts/spawns-2026-11-21/before`. O conjunto final de CFrames e os resultados estão em [artifacts/spawns-2026-11-21](../artifacts/spawns-2026-11-21/validation.json), com `reviewed-markers.json` e `baseline.json` no mesmo diretório.

## Validação efetivamente realizada

- Inspeção visual dos 15 layouts, incluindo vistas interiores/oblíquas nos casos necessários; conferência posterior dos novos pontos de Matrix, Neighborhood e Nuketown.
- Caminhos nativos de ida e volta para os 754 pontos preparados; Glacier foi reconstruído depois da correção de colisão, sem a exceção anterior de duas referências separadas.
- Todos os 15 mapas carregaram pelo controlador de Arena no Studio. A clonagem e a validação levaram aproximadamente 0,06–1,75 s por mapa nessa sessão, sem incluir download ou streaming de clientes publicados.
- Sete fontes locais e do Studio conferidas como iguais e compiladas.
- Oito testes de regressão passaram em Play: piso invisível, apoio na borda, vão no corredor, limites de Matrix, cobertura versus visão inimiga, variedade, ponto ocupado/conjunto vazio e penalidade de uso/morte.
- Em Play, entrada real na Arena e reaparecimento após morte em Crossroads: personagem pronto, 20 HP, ponto alterado e `ArenaPlaying=true`.
- Em 400 escolhas em Crossroads com um inimigo simulado olhando para leste: 34 pontos distintos, quatro setores usados, nenhuma seleção a menos de 10 studs do inimigo. O teste usa um rival controlado; não comprova balanceamento multiplayer.
- No teste puro de 12 mil sorteios com quatro pontos protegidos a distâncias diferentes, cada ponto recebeu aproximadamente um quarto das escolhas. Uso recente caiu para 439 em 3 mil escolhas contra um ponto equivalente sem penalidade.
- Um conjunto sem pontos válidos retornou `nil`. Um marcador de Matrix movido sem revisão foi rejeitado pelo carregador; ao restaurá-lo, os 48 voltaram a carregar.
- Editor temporário: 48/48 pontos de Matrix aprovados; marcador movido para fora do layout recusado. Conferidos contagens e deslocamentos das cópias guardadas.
- Em Glacier, dois rigs R15 subiram as duas escadas com movimento normal e chegaram ao platô em estado `Running`, em torno de Y=-139,31. Não foi aplicada extensão às escadas nem impulso artificial na versão final.
- `git diff --check` passou. Objetos temporários removidos; Studio em Edit.

Permanecem pendentes partidas com vários jogadores humanos, balanceamento sob lotação e pressão simultânea, avatares de tamanhos extremos, desempenho da colisão precisa em dispositivos físicos e validação em servidor publicado. As capturas e verificações locais não substituem esses testes. Nenhuma publicação foi feita.
