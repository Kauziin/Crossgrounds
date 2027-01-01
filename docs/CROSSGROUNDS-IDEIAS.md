# Crossgrounds — ideias para o hub, os modos e o ícone

## Grid de planejamento • 01/01/2027

**Versão 791 publicada.** A transição reversível de mira, as ópticas XRK e Scout, três padrões de recuo em seis armas e a iluminação de primeira pessoa estão no [registro de publicação](../ESTADO-DO-DESENVOLVIMENTO.md). Falta avaliar LT em controle físico, telas menores e agrupamentos em diferentes posturas.

**Versão 787 publicada.** Primeira etapa dos gestos por dispositivo, resumo do armeiro, carregadores compactos e simplificação dos avisos de bandeira. Continuam em aberto os vínculos alternativos por ação, perfis de controles por modo, toque avançado e demais carregadores. Bots permanecem por último.

**Atualização de 01/01.** Clãs, navegação social, placar, nome Tiroteio e seção No radar foram aplicados no Studio e no repositório local. Consulte o [estado de desenvolvimento](../ESTADO-DO-DESENVOLVIMENTO.md) para testes e limitações. A conta afetada ainda requer validação publicada. As demais frentes continuam em planejamento.

| Etapa | Frente | Escopo pedido ou problema relatado | Critério para avaliar a mudança |
| --- | --- | --- | --- |
| 1 | Clãs | Criação bloqueada por confirmação pendente que o jogador desconhece | Identificar a operação, preservar vínculos válidos e testar nova sessão com perfil persistente |
| 1 | Navegação | Recuperar acesso fácil a Grupo e Clãs ao sair de Conflito e Arena | Em ambas as interfaces, chegar a cada tela em até duas ações no lobby e voltar com foco restaurado |
| 1 | Núcleo de controles | Remapeamento completo por ação, dispositivo e contexto, com duração, repetição e combinações | Configurar ações de um novo modo sem recriar a leitura dos comandos. Evitar atrasos e ativações duplicadas |
| 1 | Placar de tempo | Corrigir o estande torto e o avatar dentro da pedra no lobby principal | Pódio nivelado, pés apoiados e corpo livre da rocha, inclusive depois de trocar o líder |
| 2 | Tiroteio | Renomear Arena para Tiroteio em português e Gunfight em inglês | Nome consistente no catálogo, entrada, HUD, resultado e saída. Preservar estatísticas anteriores |
| 2 | Grid de Jogar | Exibir também os modos planejados e especulativos | Distinguir disponibilidade e grau de certeza sem oferecer entrada ou prometer datas |
| 2 | Armamentos e outras telas | Reduzir texto, divisórias e blocos repetidos | Trocar uma peça, comparar e desfazer sem perder de vista a arma |
| 2 | HUD | Encurtar comunicações simples e intensificar a vinheta padrão | Ler a ação em uma linha sem encobrir a mira. Manter legibilidade em neve e interiores |
| 3 | Acessórios | Incluir duas miras, ampliar carregadores e aprofundar categorias simples | Conferir compatibilidade, efeito real, desbloqueio, modelo e prévia por arma |
| 3 | Transição de mira | Manter a geometria visível até a lente se aproximar e cruzar a opacidade dos retículos | Validado com RMB na versão 791. Repetir com LT, inclusive soltando e retomando a mira no meio do movimento |
| 3 | Recuo | Revisar perfis atuais e acrescentar reações horizontal, vertical rápida e diagonal | Distinguir as três em tiro único e rajada, com retorno previsível |
| 3 | Primeira pessoa | Fazer arma e braços responderem melhor à luz e à sombra do mundo | Perceber a passagem do sol à sombra sem cintilação nem perda do retículo |
| Última | Bots | Adicionar bots ao Tiroteio e manter a revisão do Conflito | Testar entrada e saída de humanos, respawn, pontuação, dificuldade e custo por servidor |

### Núcleo de controles compartilhado

Partir de [ControlDefinitions](../src/ReplicatedStorage/ControlDefinitions.luau). O jogador remapeia ações. Cada modo registra as ações disponíveis, os contextos em que valem e os padrões sugeridos. O núcleo interpreta entradas e comunica início, ativação, término ou cancelamento. Os exemplos abaixo são alternativas de configuração, sem mudança dos padrões atuais.

| Gesto | Exemplo | Regra proposta |
| --- | --- | --- |
| Pressionar | R para recarregar | Uma ativação por pressão |
| Manter pressionado | Segurar o botão direito para mirar | Começa imediatamente e termina ao soltar |
| Segurar por duração | Segurar R para inspecionar | Ativa ao atingir o tempo configurado. Soltar antes cancela a espera |
| Apertar repetidamente | Duas pressões em B para esquivar | Configurar quantidade e intervalo máximo, exigindo soltura entre pressões |
| Combinar botões | LB + X para uma ação especial | Reconhecer botões juntos ou modificador mantido. Suprimir a ação simples concorrente |

**Remapeamento.** Propor vínculos principal e alternativo para teclado e mouse, controle e botões virtuais compatíveis. Salvar preferências globais e exceções por modo. Preservar configurações existentes, restaurar por ação ou perfil e atualizar as dicas da Clássica, Neo e HUD. Oferecer alternância como alternativa a segurar quando fizer sentido.

**Conflitos.** Distinguir menus, lobby, partida, chat e captura de novo comando. Avisar sobre sobreposições no mesmo contexto antes de salvar. Se R curto recarrega e R longo inspeciona, resolver o toque ao soltar e consumir o comando após a inspeção. Para ações imediatas como tiro e mira, impedir combinações ambíguas que imponham espera. Ao abrir menus, perder foco, desconectar o controle ou trocar de modo, cancelar gestos ativos e limpar sequências parciais.

**Teste futuro.** Remapear e reabrir o jogo. Conferir persistência e dicas. Simular uma ação exclusiva de um modo novo, validar os limites de duração e intervalo, testar combinações com soltura em ordens diferentes e sair da partida enquanto mira. Nenhuma ação deve ficar presa ou disparar também no lobby.

### Retorno ao lobby e leitura das telas

Reproduzir primeiro a sequência lobby → Conflito → lobby → Arena → lobby e depois a ordem inversa. Conferir saída manual e fim de partida. Verificar se um menu mantém o foco ou captura comandos depois de fechar. Proposta de rota comum na Clássica e na Neo — **Lobby → Social → Grupo ou Clãs**. Voltar deve selecionar novamente a opção anterior. Separar a dificuldade de chegar a Clãs do bloqueio ao fundar um clã.

No placar de tempo, inspecionar o pivô do conjunto, a normal do piso e o ponto onde o avatar é montado. Nivelar a base e definir um apoio próprio para os pés. Conferir avatares baixos e altos de frente, de lado e pelo caminho de entrada do lobby.

No armeiro, dar o maior espaço à arma. Uma faixa de categorias abre apenas as peças compatíveis. Mostrar nome, estado e até três diferenças relevantes no item selecionado. Deixar valores completos em **Detalhes**. No controle, trocar categoria pelos ombros e manter a última seleção. No toque, usar uma faixa inferior sem cobrir a peça. Aplicar a mesma hierarquia a carreira, perfil, clãs e grupo, mantendo custos, requisitos e confirmações visíveis no momento da decisão.

| Situação | Chamada curta proposta | Informação complementar |
| --- | --- | --- |
| Carrego a bandeira | Volte à base | Marcador da base |
| Aliado com a bandeira | Escolte o aliado | Nome sobre o aliado |
| Inimigo com a nossa | Intercepte o portador | Última posição permitida |
| Captura bloqueada | Recupere nossa bandeira | Indicador de devolução |

Reservar a segunda linha para duas condições simultâneas ou uma explicação indispensável. Testar a vinheta atual e duas alternativas com 15% e 25% mais intensidade relativa nas bordas. Manter centro limpo, ajuste manual, redução de efeitos e preferência já salva. Conferir 720p, HUD a 80%, texto ampliado e traduções longas.

### Catálogo proposto para Jogar

Manter os modos jogáveis primeiro. Reunir os futuros em uma seção recolhível **No radar**, com detalhes e sem botão de entrada. As classificações abaixo são propostas editoriais.

| Modo | Apresentação sugerida |
| --- | --- |
| Conflito | Jogável |
| Tiroteio / Gunfight | Jogável após a troca do nome exibido de Arena. Preservar a chave interna existente |
| Duels e Get Out | Manter a disponibilidade informada pelo servidor |
| Tower Defense clássico | Planejado. Perspectiva a decidir |
| Tycoon | Conceito. Tema em aberto |
| Roguelike | Especulação. Árvore de habilidades e combinações |

### Armas e primeira pessoa

- **Miras.** Prototipar uma reflex aberta de 1,35× com círculo e ponto e uma prismática de 2,75× com chevron e marcas inferiores. São hipóteses de zoom e desenho. Comparar às ópticas existentes antes de produzir modelos. Medir campo de visão, obstrução, alinhamento e sensibilidade ao mirar.
- **Carregadores.** Montar uma matriz por arma. Onde só existe o padrão, propor um estendido. Onde já existe extensão, preservar o que o jogador possui e propor duas opções adicionais, compacta com menos munição e mais mobilidade e de alta capacidade com a troca inversa. Evitar duplicar capacidades existentes. Avaliar modelos próprios quando o volume mudar, conferindo encaixe, mãos e recarga em primeira e terceira pessoa. Tratar tubos e sistemas de alimentação especiais separadamente.
- **Outras peças em estudo.** Coronha leve para transição de corrida, empunhadura para controle lateral e freio de boca para o pico vertical. Comparar cada troca contra a arma original. Conferir que a descrição, a prévia e o resultado em jogo concordam.
- **Recuo.** Partir de `WeaponRecoilProfiles` e `WeaponRecoil`. Já existem deslocamento lateral da câmera, elevação e recuperação. Separar oscilação lateral alternada e limitada, pancada vertical de subida rápida e retorno mais lento, e diagonal com tendência lateral por rajada. Medir deslocamento da mira, movimento visual da arma e agrupamento dos impactos separadamente para evitar penalidade duplicada. Comparar em pé, agachado e mirando a 30 e 60 FPS.
- **Iluminação.** Comparar o mesmo equipamento ao sol, sob cobertura e em interior com luz local. Verificar primeiro como a primeira pessoa é renderizada. Se precisar simular sombra, suavizar a transição e limitar o custo de amostragem. Preservar contraste do retículo e conferir em qualidade gráfica baixa.

### Bots por último

Compartilhar percepção, navegação e limites de processamento com a [revisão do Conflito](PLANO-CONFLITO-2026-12-31.md). Para Tiroteio, priorizar busca de contato, cobertura, flanco curto, recarga segura e proteção de respawn. Não importar tarefas de bandeira. Proposta em aberto — preencher vagas e ceder espaço a humanos sem interromper um duelo. Definir elegibilidade de XP e ranking antes da ativação. Medir tempo até contato, mortes após nascer, tempo travado e custo em partidas vazias, mistas e cheias.

## Identidade do hub

O Crossgrounds continua sendo um hub de jogos no Roblox. Cada modo pode ter identidade visual própria, e o ícone principal representa o hub. A [tela Jogar](../src/StarterPlayer/StarterPlayerScripts/ModePresentation.luau) apresenta Conflito, Tiroteio, Duels e Get Out, além da seção No radar.

## Novos modos

- **Tower Defense clássico.** Projeto que Kauê pretende desenvolver por preferência pessoal. A perspectiva pode ser 2D ou isométrica. As unidades defensivas são torres e outras estruturas, sem personagens no lugar das torres.
- **Tycoon.** Incluir no catálogo do hub. Tema e mecânicas em aberto.
- **Roguelike.** Possível modo com uma árvore de habilidades extensa e muitas opções de melhorias e combinações.

## Ícone Nexus

Quatro segmentos diagonais formam um X ao redor de um losango central. Usar o ciano `#1AE0E8` do [tema Crossgrounds](../src/ReplicatedStorage/Crossgrounds/ThemeCatalog.luau) sobre fundo escuro, sem texto ou slogan.

Aplicar um gradiente dentro de cada segmento. O eixo de cada gradiente segue a respectiva diagonal da rosa dos ventos: noroeste, nordeste, sudeste e sudoeste. Os tons e a intensidade ficam em aberto para ajuste visual em tamanho de ícone.
