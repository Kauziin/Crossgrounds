# Estudo dedicado: diversidade e dificuldade dos bots
Data: 20/11/2026. Projeto: Crossgrounds (ALPHA).
Escopo: estudo das fontes atuais. Nenhuma mudança funcional na IA nesta etapa.

## Diagnóstico

A queixa é compatível com limitações concretas da combinação entre decisão, navegação e percepção. O código já permite disparar em movimento: BotCombat.Update aumenta o erro em 30% quando a velocidade supera 3 studs/s, mas não proíbe o tiro. Portanto, a solução não deve partir da premissa de que falta simplesmente liberar o disparo correndo.

As causas abaixo foram identificadas por inspeção das fontes. Não foi feita nesta etapa uma bateria de partidas instrumentadas, nem medição de taxa de acerto, tempo parado ou dificuldade percebida. Separar evidência estática e hipótese de execução é necessário para escolher a intervenção correta.

## 1. Movimento de combate e navegação usam escalas incompatíveis

Em BotRuntime.luau:43–54, o estado Engage aproxima até uma distância preferida, recua se estiver perto e, na faixa intermediária, produz deslocamento lateral senoidal com amplitude de 6 studs.

Em BotNavigation.luau:61–67, uma nova meta só substitui a anterior quando muda mais de 10 studs. Em :76–87, atingir uma região de aproximadamente 2,8 studs encerra o movimento.

Consequência provável: muitas pequenas atualizações de strafe são descartadas. Ao atingir a meta antiga, o bot para; uma decisão seguinte pode continuar propondo uma diferença insuficiente para reiniciar o deslocamento. A amplitude completa pode ultrapassar o limiar em algumas condições, portanto isso não demonstra que todo bot sempre ficará parado.

Recomendação: separar navegação de percurso e locomoção tática. O pathfinding conduz até uma área de combate; um controlador local mantém strafe, recuo e aproximação com destinos curtos, duração e compromisso próprios. Não reduzir globalmente o limiar de pathfinding: isso pode aumentar replans e congestionar os quatro cálculos de caminho por segundo disponíveis.

A escolha do lado deve verificar piso, espaço para o corpo e risco de queda, mantendo a proteção existente contra água/atalhos inseguros. Movimento lateral deve manter o olhar voltado para o alvo, sem usar a orientação da corrida como direção exclusiva da mira.

## 2. O sensor considera candidatos, mas só conserva um contato

BotPerception.luau:11–35 constrói candidatos dentro de 190 studs e do cone visual, ordena por distância com bônus de 22 studs para manter o alvo atual, verifica até três candidatos e encerra no primeiro visível. memory guarda um target, uma posição e uma velocidade.

Isso não equivale a ignorar a existência de outros personagens, mas não fornece ao decisor uma representação de ameaça múltipla. Ele não recebe quantidade de inimigos visíveis, flanco descoberto, pressão de dano, proximidade de aliados ou exposição a dois ângulos.

Recomendação: manter um conjunto pequeno de contatos observados, cada um com última posição vista, velocidade estimada, instante da observação, confiança e visibilidade. O alvo de tiro continua único, mas a decisão usa o conjunto para avaliar risco.

Uma pontuação inicial deve considerar: ameaça imediata, dano recebido recentemente, portador da bandeira, alcance útil da arma, exposição, distância e custo de trocar de alvo. Aplicar histerese e tempo mínimo de compromisso para evitar alternância a cada frame. Sair da prioridade atual imediatamente apenas por morte, perda prolongada de visão ou ameaça muito superior.

Esse conjunto deve conter observações legítimas. Não usar posição atual de inimigo oculto para apontar ou planejar um flanco perfeito; o código atual já quantiza pistas sonoras, e esse princípio deve ser preservado.

## 3. Intermitência de visão pode impedir a reação de completar

BotCombat.luau:23 rejeita observações mais antigas que Scan + 0,15 s. BotPerception.luau:31–34 reinicia acquiredAt quando muda o alvo ou recupera a visibilidade. O perfil Regular precisa de 0,45–0,8 s para reagir.

O sensor compartilha orçamento global de visão. Ele também marca visible=false antes de conseguir testar um contato. Se o orçamento acabar, isso pode representar ausência de observação naquele instante, e não uma parede efetivamente detectada.

Hipótese a medir: movimento, oclusão breve ou falta de orçamento provocam reacquisições repetidas; a janela de reação reinicia antes de permitir o tiro. Não há medição nesta tarefa que estabeleça a frequência desse caso.

Recomendação: distinguir visto, bloqueado e não consultado. Preservar memória de aquisição durante interrupções curtas e reduzir confiança com o tempo. Isso não autoriza tiros através de paredes: a linha de tiro e a colisão continuam sendo verificadas no disparo autoritativo.

Distribuir o orçamento de visão de maneira justa entre agentes, com prioridade limitada para ameaças próximas. Medir por bot quantas consultas foram adiadas por orçamento.

## 4. Existe erro de mira em movimento, mas não uma intenção de combate durante corrida

BotCombat.luau:28–41 já combina orientação independente, erro aumentado em movimento, tempo de reação, aquisição angular e pausas de rajada. O ritmo atual sorteia pausas de 0,35–0,8 s depois de pequenas rajadas, com lógica compartilhada entre diferentes armas.

BotRuntime usa velocidades por papel; não existe uma política tática explícita de avanço atirando, corrida de reposicionamento, tiro de cobertura ou parada curta para precisão.

Recomendação:

- Avanço com tiro: deslocamento moderado, rajadas curtas e precisão reduzida.
- Travessia rápida: prioridade ao movimento e a cobertura; tiro apenas quando a postura e a arma permitirem.
- Recuo sob pressão: observar o agressor, disparar rajadas e procurar uma saída segura.
- Sniper: escolher posição, disparar, romper exposição e reposicionar; evitar a mesma rotina lateral de um soldado com SMT.
- Recarga: buscar proteção antes de entrar no estado, quando houver alternativa válida.

A dificuldade deve crescer pela escolha de posição e oportunidade. Aumentar apenas a precisão não resolve a passividade nem a leitura limitada do combate.

## 5. Personalidade existe, mas precisa influenciar planos concretos

BotProfiles já contém seis personalidades e quatro dificuldades. BotDecision usa personalidade em escores de Objective, Engage e Retreat. Entretanto, BotRuntime converte esses estados em um conjunto pequeno de movimentos; a diversidade de nomes não garante diversidade visível.

CTFBotObjectives também possui corredores e papéis fixos. Guardiões recebem um posto defensivo estável; ficar parado nesse caso pode ser intencional. O problema é não alternar entre posto, ângulo de observação, contenção de avanço e reposicionamento quando pressionado.

Proposta de planos:

| Perfil | Plano característico | Resposta à pressão |
| --- | --- | --- |
| Agressivo | avançar até alcance útil, pressionar com rajadas | buscar outro ângulo se a linha frontal falhar |
| Defensivo | proteger acesso e devolver bandeira | recuar para segunda posição |
| Flanqueador | escolher rota lateral disponível | abandonar flanco descoberto ou sem apoio |
| Objetivo | capturar, interceptar e escoltar | trocar combate opcional por progresso do objetivo |
| Suporte | acompanhar aliado, cobrir recarga e travessia | evitar concentrar todos no mesmo alvo |
| Cauteloso | usar cobertura e escolher exposições curtas | romper contato quando cercado |

Manter traços durante a partida, mas variar o plano segundo observações. A identidade permanente já implementada ajuda o jogador a reconhecer esses comportamentos.

## Arquitetura proposta

Percepção de múltiplos contatos → avaliação de ameaça → intenção tática → locomoção local/percurso → mira e disparo autoritativo.

Cada camada deve informar o motivo da sua decisão. Exemplos: segurando ângulo, flanqueando, fora do alcance útil, esperando reação, linha bloqueada, consulta de visão adiada, sem saída lateral segura.

O núcleo de dano, munição e validação de tiro existente permanece como autoridade. A proposta altera as entradas e decisões da IA, sem criar um caminho especial que ignore paredes, munição ou proteção de spawn.

## Sequência recomendada de implementação futura

1. Instrumentar tempo parado em contato, disparos aceitos/negados por motivo, reacquisições e consultas adiadas.
2. Corrigir a locomoção lateral e a distinção entre oclusão e falta de orçamento.
3. Introduzir memória de múltiplos contatos e arbitragem de alvo.
4. Implementar planos distintos por arma e personalidade.
5. Adicionar coordenação leve: evitar aglomeração, dividir ângulos e apoiar portador da bandeira.
6. Ajustar dificuldade após comparar os mesmos cenários e posições iniciais.

Cada etapa deve ser validada antes da seguinte, para distinguir melhora tática de aumento de precisão.

## Cenários e critérios de avaliação

| Cenário | Evidência necessária |
| --- | --- |
| Duelo aberto | bot se desloca lateralmente e dispara quando tem linha válida |
| Dois inimigos por ângulos diferentes | reconhece pressão múltipla e escolhe alvo/saída coerentes |
| Oclusão breve | não reinicia reação indefinidamente; não atira através da parede |
| Recarga sob fogo | procura posição segura quando existe uma |
| Sniper exposto | altera posição após disparo/pressão, sem acertar perfeitamente correndo |
| Bandeira roubada | interceptação compete com duelos sem objetivo |
| Ponte estreita | strafe não provoca queda nem atravessa água |
| Vários bots na mesma passagem | distribui posição e respeita orçamento de caminhos |
| Jogadores de níveis diferentes | dificuldade cresce sem percepção oculta ou reação instantânea |

Medir proporção de tempo parado com inimigo visível, disparos enquanto se move, tempo até primeiro tiro, distribuição dos motivos de recusa, trocas de alvo, dano recebido de múltiplos inimigos, sucesso de objetivo e custo de CPU/visão/caminhos por agente.

Não proponho valores de aprovação numéricos sem uma linha de base. O primeiro lote de medições deve definir metas e testar se o combate ficou mais difícil e mais legível para jogadores reais.

## Estado ao encerrar

Estudo concluído em análise estática, com hipóteses de execução explicitadas. Não foram alterados BotRuntime, BotNavigation, BotPerception, BotDecision, BotCombat, BotProfiles ou CTFBotObjectives. A implementação dessa proposta depende de uma etapa posterior.

