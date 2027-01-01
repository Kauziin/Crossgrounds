# Reformulação dos bots — 20/11/2026

## Entrega

Onze fontes de servidor alteradas no Studio e no repositório local. Backup: `ServerStorage.Development.Revisions.BotOverhaulBaseline_20261120`. O Studio terminou em Edit; não houve publicação.

A neve foi entregue separadamente antes dessas alterações: volume de 180×60×180 studs, centro 22 studs acima da câmera, duração 6–8 s e emissão por qualidade 64/110/170/250. Foi conferida em Play e comunicada ao usuário como pronta para publicação. Não foi verificado se o usuário efetivamente a publicou.

## Aparência, integridade e spawn

A implementação anterior substituía somente o Humanoid de um corpo que podia ter sido remodelado por ApplyDescriptionAsync. Ao mesmo tempo, a aplicação do avatar era assíncrona e podia tentar modificar um Humanoid que já estava sendo substituído. Isso criava uma corrida e não preservava necessariamente a altura de quadril/escala do corpo.

Agora a aparência é preparada como um rig R15 completo por CreateHumanoidModelFromDescriptionAsync, com escala normalizada. Esse caminho é suportado pela [documentação oficial de Players](https://create.roblox.com/docs/reference/engine/classes/Players). O bot aguarda a preparação antes de entrar em campo. Cada vida restaura um clone íntegro desse rig dentro do mesmo Model externo; identidade, arma, dificuldade e registros continuam associados ao participante.

O rig inclui o Humanoid correspondente à aparência. O Animate vem do template local, e scripts presentes no modelo gerado são removidos. Corpos não são mais remodelados durante o combate. Falhas de busca da descrição têm três tentativas; uma demora superior a 15 s permite um rig provisório seguro, com diagnóstico de erro. Não há garantia de disponibilidade do serviço remoto de avatares.

O spawn usa raycast e deslocamento baseado no HipHeight e no tamanho da raiz. Pontos sem piso, em água ou com inclinação inadequada são descartados. A restauração também limpa ancoragem e velocidade residual.

## Dificuldades mistas

A mistura é calculada sobre os bots ativos, com arredondamento pelos maiores restos. Identidades e armas não mudam para acomodar o arredondamento. Dificuldades existentes são preservadas onde a nova quota permite; uma alteração necessária é reconhecida pela execução da IA.

| Dificuldade | Participação alvo | Reação configurada | Intenção de mira | Cadência automática |
| --- | ---: | ---: | ---: | ---: |
| Recruta | 40% | 1,5–2,6 s | 25% | 35% |
| Regular | 30% | 0,45–0,70 s | 58% | 60% |
| Casca-grossa | 20% | 0,20–0,32 s | 78% | 80% |
| Veterano | 10% | 0,12–0,20 s | 90% | 100% |

A intenção de mira controla erros deliberados e o ajuste angular. **Não representa uma taxa garantida de acertos:** paredes, distância, movimento, arma e colisão continuam determinando os resultados. A cadência é uma limitação nominal do controlador; o resultado medido depende também dos ticks, da validação da arma, das rajadas nativas e da recarga.

Com dez bots, a distribuição é 4/3/2/1. Com onze, 5/3/2/1. Com doze, 5/4/2/1. Os perfis técnicos são Recruit, Regular, Hardened e Veteran.

Recrutas vagam por pequenas metas seguras e usam reação lenta, erro amplo e pausas. Regulares mantêm maior compromisso com os objetivos. Casca-grossa e veteranos usam locomoção tática, orientação para o inimigo e rajadas sem as pausas artificiais dos perfis básicos. Veteranos priorizam confronto quando têm contato, mas saúde baixa pode fazê-los recuar.

## Percepção e combate

- O sensor mantém múltiplos contatos observados e a quantidade de ameaças, em vez de apenas uma referência de alvo.
- Portadores de bandeira recebem prioridade para os perfis táticos.
- Falta de orçamento de visão não apaga imediatamente uma aquisição recente; uma interrupção breve não reinicia automaticamente toda a reação.
- Contatos antigos expiram; a seleção não concede posições atuais de inimigos ocultos.
- Dano e colisão continuam no servidor. A mira dos NPCs pode usar o caminho de ADS quando o perfil está tentando mirar, evitando somar indiscriminadamente a dispersão ampla de hipfire ao erro próprio da IA.
- Mudanças de perfil não reabastecem gratuitamente uma Tool existente.
- O controlador foi ajustado para atualização de combate de até 60 Hz; percepção, decisão e navegação mantêm seus intervalos/orçamentos separados.

## Movimento tático

A navegação de percurso continua usando pathfinding. O movimento curto de combate possui uma operação própria de steering, que reutiliza testes de obstáculos, apoio e água sem exigir que a meta mude mais de dez studs.

Perfis táticos alternam deslocamentos laterais de curta duração e testam direções alternativas quando o primeiro destino é inseguro. Buscam cobertura disponível no mapa quando pressionados por múltiplos contatos. Veteranos também podem saltar com intervalo, quando estão apoiados no chão.

Casca-grossa carregando bandeira tenta manter progresso pelo percurso, e a seleção de corredor considera risco baseado nos contatos observados recentemente. Veteranos com contato podem priorizar limpar a área antes de seguir o objetivo. Não foram adicionadas posições ocultas de jogadores ao planejamento.

## Recuperação de IA

O runtime informa se está ativo, registra erro e contabiliza reinícios. Um personagem vivo cuja IA deixou de executar pode ser reiniciado pelo gerenciador com intervalo de dois segundos, evitando permanecer imóvel indefinidamente depois de um erro transitório.

Esse mecanismo é recuperação, não substituto da investigação de erros recorrentes.

## Validação realizada

### Verificações isoladas

- Compilação das onze fontes.
- Contagem total e arredondamento das quotas para elencos de 0 a 30.
- Distribuição exata 4/3/2/1 para dez participantes.
- Veterano com saúde baixa e duas ameaças escolheu Retreat no cenário testado.
- Sensor com três alvos em linhas de visão sintéticas registrou três contatos e priorizou o portador da bandeira.
- Adiar a próxima consulta por orçamento preservou a aquisição recente.

### Play local

- Onze bots carregaram avatares de outras contas, com AvatarLoaded verdadeiro e Humanoids vivos.
- Mistura observada: cinco recrutas, três regulares, dois casca-grossa e um veterano.
- As alturas de quadril observadas variaram com o corpo, aproximadamente entre 1,97 e 2,55 studs.
- Um bot morto voltou vivo, no mesmo Model externo, com mesma identidade, arma e dificuldade; havia 16 Motor6Ds conectados e uma morte contabilizada.
- Na primeira amostra de oito segundos, dez bots se deslocaram aproximadamente 12–94 studs; um ficou quase parado.
- Após o refinamento da locomoção, a amostra de dezoito segundos registrou deslocamento para todos os onze, aproximadamente 58–256 studs.
- Foi registrado disparo durante deslocamento e um agente com duas ameaças percebidas.
- Em janela de combate anterior, veterano registrou 210 disparos e 963 de dano acumulado; um casca-grossa registrou 249 disparos e 376 de dano. São observações de uma sessão, sem comparação controlada entre armas.
- Ao forçar o indicador de IA inativa de um bot vivo, houve um reinício, retorno ao estado ativo e preservação da munição (30 → 30).
- Não foram observados erros BotRuntime, falhas de avatar ou de piso de spawn nas janelas inspecionadas.

## Limites

Não houve servidor publicado, partida com múltiplos humanos reais nem medição controlada de 90% de acerto ou da cadência efetiva por arma. A mistura, a reação, a mira e a cadência foram configuradas; dificuldade percebida ainda exige avaliação humana.

Amostras curtas de deslocamento não eliminam todo congestionamento ou imobilidade em todos os mapas. A busca de cobertura depende das estruturas de cobertura disponíveis; testes de bandeira, corredores, pulos e pressão por múltiplos inimigos precisam de partidas mais longas.

Os últimos ajustes de reação à saúde baixa, repetição da busca de avatar e recuperação foram compilados; a recuperação teve novo Play. Não foi feito um torneio de balanceamento dos quatro perfis.

Erros de ativos de áudio e plugins preexistentes continuam fora deste escopo. A confirmação de que o problema relatado deixou de ocorrer fora do editor ainda depende da versão publicada.

