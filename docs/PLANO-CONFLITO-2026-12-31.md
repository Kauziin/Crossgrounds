# Crossgrounds | Plano do patch de Conflito

31 de dezembro de 2026 · Combate e segunda etapa de interface aplicados no Studio e nas fontes locais. Bots ficam por último. Os valores de aceitação abaixo são metas iniciais de teste.

## 1. Combate e leitura da partida

As capturas mostram três decisões que precisam ser rápidas. Com a bandeira na mão, para onde eu vou? Perdendo de 0 a 1 com 37 segundos, quem devo proteger? Sobre a neve, quantos tiros ainda tenho?

**Já em teste.** O placar ganha contraste e o relógio muda de cor nos últimos 45 s. Um aviso de evento dura cerca de quatro segundos e dá lugar a uma ordem persistente. A instrução genérica sai enquanto o cartão está visível. Saúde e munição da Neo têm fundo escuro e usam o valor numérico junto com a cor. O botão de saída passa a indicar sua ação. O tiro livre acompanha a velocidade. O agachamento gira a arma e ajusta os braços. A confirmação de acerto abre espaço no som dos disparos.

[ODEN em pé, na coleta da bandeira](../artifacts/conflito-2026-12-31/oden-em-pe.jpg) · [ODEN agachado, com instrução persistente](../artifacts/conflito-2026-12-31/oden-agachado.jpg)

**Próxima revisão do HUD.** Organizar as duas interfaces pelas mesmas prioridades. Preservar o estilo de cada uma e compartilhar a regra que escolhe ação, texto, som e destino.

| Situação | Ordem principal | Complemento proposto |
| --- | --- | --- |
| Sem ameaça à bandeira | Avance | Destino no mundo e distância até o objetivo |
| Eu carrego a bandeira | Volte à sua base | Destacar a rota de volta e retirar a bandeira lateral redundante |
| Aliado carrega | Escolte | Nome e distância até o aliado, legíveis na neve |
| Roubaram a nossa | Intercepte | Última posição permitida pelas regras, sem rastrear adversários ocultos |
| As duas estão fora | Proteja ou recupere, conforme a função | Explicar o bloqueio da captura e o tempo de devolução |
| Últimos segundos | Manter a ordem do objetivo | Relógio em destaque, uma chamada curta e sem repetição por quadro |

Reservar o centro para mira, impactos e alvos. Limitar a largura do feed para não cobrir a segunda ordem. A [votação de mapa](../artifacts/interface-2026-12-31/votacao.jpg) agora começa recolhida e abre acima do painel de munição em 720p. Conferir as demais resoluções. Na Clássica, testar também o painel de vida com nomes longos. No toque, reservar as áreas dos botões e impedir que o placar comprima os avisos sobre a mira.

**Aceite.** Reproduzir as quatro capturas com HUD em 80%, fonte em 90% e depois em 135%, alto contraste e movimento reduzido. Conferir 720p, 1080p e celular horizontal. Com uma olhada de um segundo, um jogador deve identificar ação, tempo e munição sem depender só da cor. Testar os cinco estilos de mira com e sem acessórios, transições de mira e recarga, silenciador e rajada. Ouvir os acertos com alto-falantes e fones, inclusive com o volume de confirmação zerado.

## 2. Perfil e personalização

**Segunda etapa aplicada.** O [editor de camadas](../artifacts/interface-2026-12-31/editor.jpg) reúne prévia, reordenação, RGB, código hexadecimal, modelos, restauração, desfazer e salvamento. Os [emblemas](../artifacts/interface-2026-12-31/emblemas.jpg) usam imagens do atlas existente. A comparação lado a lado com o estado salvo e a validação com controle físico ainda estão pendentes.

A captura de edição original corresponde a `FrameLayerEditor`. A prévia pertence à página de composição e some quando o editor de uma camada é aberto. O jogador ajusta uma cor que não vê no cartão. Resolver esse fluxo antes de ampliar o catálogo.

| Área em 720p | Conteúdo e interação |
| --- | --- |
| Esquerda, fixa | Cartão real do jogador, comparação com o salvo e quatro miniaturas de camada em ordem |
| Direita, edição | Modelo selecionado, amostra de cor, campo hexadecimal e controles R, G, B com valor de 0 a 255 e botões separados |
| Galeria | Miniaturas com nome, seleção, bloqueio e requisito. Mostrar os disponíveis primeiro |
| Rodapé fixo | Salvar, desfazer e voltar. Remover camada fica separado de salvar |

Usar superfície opaca, foco visível e texto de pelo menos 16 px em 720p nas ações principais. Evitar o rótulo misto em inglês e português. Direcional vertical troca o campo, horizontal ajusta o valor, A confirma e B volta preservando o rascunho. No mouse, aceitar arraste e digitação. No celular, manter prévia compacta acima dos controles e rolar apenas o conteúdo. Reutilizar o mesmo padrão em títulos, emblemas e cartões de `ProfileCustomizationView`.

**Aceite.** Criar, recolorir, reordenar e salvar quatro camadas usando apenas o controle. Reabrir o perfil e comparar. Testar hexadecimal inválido, remoção, modelo bloqueado e falha ao salvar. A prévia e o foco devem sobreviver ao erro.

## 3. Menu Jogar, Clássica e Neo

**Segunda etapa aplicada.** A [Clássica](../artifacts/interface-2026-12-31/jogar-classica.jpg) e a [Neo](../artifacts/interface-2026-12-31/jogar-neo.jpg) compartilham lista, confirmação e ações. O arsenal de Conflito aceita preparação no lobby. Entradas remotas ainda precisam de teste entre servidores.

Unificar as decisões de entrada hoje distribuídas por `HubController`, `NovaHubView` e `JoinMenu`. Primeiro mostrar os modos disponíveis, com objetivo, duração aproximada quando conhecida e disponibilidade. Ao selecionar Conflito, mostrar **Entrar na partida** em destaque, **Treinar** e **Escolher kit** como ações secundárias. Manter a última seleção ao voltar. Preservar a lista na Clássica e a navegação visual da Neo.

Modelar os estados disponível, solicitando entrada, pronto, transferindo, indisponível e falha. Cada estado exibe uma ação principal clara. Distinguir entrada local de espera entre servidores e oferecer nova tentativa sem duplicar pedidos.

**Aceite.** Do menu Jogar até a solicitação de entrada, no máximo duas confirmações para um modo disponível. Testar clique duplo, retorno do treino, cancelamento, modo bloqueado e perda de resposta nos dois estilos com teclado, controle e toque.

## 4. Progressão e clãs

**Segunda etapa aplicada.** [Carreira](../artifacts/interface-2026-12-31/carreira.jpg) mostra XP restante e próximo item de conta. A ficha do arsenal usa o nível da arma. O [clã](../artifacts/interface-2026-12-31/cla.jpg) mostra progresso pessoal e coletivo, e a lista de convites inclui expiração. A criação e as leituras foram exercitadas em sessão de Studio.

O serviço de carreira roda no Studio ou quando `ServerStorage.CareerCutoverApproved` está ativo. O atributo estava ausente no place inspecionado. O serviço de clãs marca a sessão de Studio como temporária. Verificar os caminhos de produção separadamente antes de atribuir a falta de progresso a um bug de tela.

- **Primeira sessão.** Seguir um perfil novo de treino até uma partida, captura, recompensa e primeiro desbloqueio. Exibir XP recebido por ação, saldo, próximo benefício, requisito e caminho até equipar. Conferir totais de treino, bots e jogadores e impedir duplicação ao reconectar. Verificar os valores locais usados na ausência de configuração remota.
- **Clã.** Separar sem clã, convite pendente, membro e líder. Mostrar convite válido, expiração, lotação e permissões para cada ação. Conferir criação, aceite simultâneo, saída, transferência de liderança e reconexão em duas contas.
- **Persistência.** Comparar perfil legado e migrado com cópias de teste. Simular falha de gravação e retomada. Validar saldo, itens, camadas, prestígio e vínculo de clã entre servidores antes de habilitar uma migração.

## 5. Direção de arte

Antes de produzir imagens, aprovar a linguagem de formas a partir de três casos de uso, bandeira em combate, medalha de captura e emblema de clã. Proposta inicial de silhuetas simples, contorno legível em 20, 32 e 64 px e variações de forma para diferenciar os estados sem depender de vermelho e verde. Conferir fundo de neve e lobby escuro. Depois da aprovação, mapear os ícones já existentes, preencher as lacunas e substituir emojis por imagens com texto alternativo. Nenhum asset novo foi gerado nesta etapa.

## 6. Bots que convertem vantagem em captura

**Diagnóstico.** Em uma rodada anterior de Riverside, o placar ficou em 0 a 0 durante 300 s. Houve quatro eliminações e nenhum evento de bandeira. De 1.001 amostras individuais de bots vivos, 884 ficaram abaixo de 1 stud/s. A amostra inclui sentinelas em guarda. Precisamos distinguir uma defesa deliberada de um atacante preso. Uma rodada não representa a média pública.

Em `CTFBotObjectives:Objective`, a escolta é escolhida antes da função de guardião. Os destinos usam dois deslocamentos por paridade do slot. Vários bots podem buscar o mesmo ponto. A interceptação depende de o portador já ser o alvo na memória. O portador busca a própria base mesmo se ainda não puder pontuar. São hipóteses para reproduzir o agrupamento observado.

1. **Medir antes de mudar.** Registrar por bot função, objetivo, distância restante, último progresso, alvo visível, motivo de parada, tempo em fila e resultado de rota. Amostrar em intervalos, agregar por equipe e mapa e excluir espera de início, morte, guarda e cobertura deliberada da métrica de travamento.
2. **Dividir tarefas.** Reservar escolta para até dois aliados próximos com posições distintas, um adiante e outro cobrindo a lateral. Manter defesa quando houver risco. Direcionar os demais para as rotas de interceptação, sem compartilhar posições de inimigos invisíveis. Reavaliar em roubo, queda, morte do portador e mudança no placar. Usar um intervalo mínimo entre trocas fora de emergências.
3. **Concluir a jogada.** Com caminho livre, o portador corre para pontuar. Se a captura estiver bloqueada, procura cobertura perto da base e a equipe destaca alguém para recuperar a bandeira. Em vantagem no fim da partida, fechar rotas de retorno. Perdendo por um ponto, priorizar escolta e interceptação em vez de continuar de guarda longe da jogada.
4. **Destravar rotas e controlar custo.** Aproveitar fila, detecção de bloqueios e contadores de `BotNavigation`. Priorizar portador e recuperação, descartar destinos vencidos, variar corredor após falhas e evitar que dois bots reservem o mesmo ponto. Começar com o orçamento de `BotProfiles` de quatro rotas por segundo, duas simultâneas e 120 consultas de visão por segundo. Medir o custo no servidor antes de aumentar qualquer limite.
5. **Diferenciar dificuldade.** Variar reação, memória, rajadas, troca de cobertura, previsão de deslocamento e recarga segura. Conservar o erro humano e a necessidade de linha de visão.

**Aceite.** Comparar dez rodadas por mapa com as mesmas equipes antes e depois. Incluir caminho aberto, passagem bloqueada, duas bandeiras fora e 0 a 1 aos 37 s. Registrar tempo até o primeiro roubo, capturas por roubo, tempo parado sem motivo, fila de rotas e tempo de processamento no percentil 95. Meta inicial de reduzir pela metade o tempo parado sem motivo, mantendo o orçamento de navegação. Conferir que ao menos um defensor permanece quando a base está ameaçada e que um portador desimpedido conclui o trajeto.
