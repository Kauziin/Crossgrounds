# Correções de resposta, placares, bots e contorno — 20/11/2026

## Entrega

Foram alteradas **26 fontes** no place principal Crossgrounds (ALPHA), Place 4375993208, Universe 1404405130, e no repositório local RobloxStudio. O Studio terminou em **Edit**, com simulador de dispositivos desativado e viewport padrão restaurado. Não houve publicação, commit nem acesso de teste aos dados persistentes reais.

Backup das fontes anteriores: `ServerStorage.Development.Revisions.ProductionReliabilityMatchRosterBaseline_20261120`.

As alterações anteriores do repositório foram preservadas. Cópias adicionais dos arquivos locais anteriores estão em `C:\Users\Kauziin\Documents\ChatGPT\Crossgrounds\artifacts\correcoes-servidor-2026-11-20\repository-before`.

## Resposta do servidor e carregamento

- **Rankings:** o RemoteFunction passa a responder com o cache local. Leitura do Top 100, indexação e resolução de nomes ficam em tarefas separadas. A consulta inicial não percorre outras dez páginas para procurar a posição pessoal. Fora do conjunto consultado, a interface informa a limitação sem inventar uma posição.
- **Nomes:** até quatro resolvedores simultâneos; nomes ainda pendentes usam identificação provisória. A lista deixa de aguardar a resolução sequencial de cem nomes.
- **Indexação:** no máximo dois workers e uma gravação em andamento por perfil. A confirmação de salvamento da carreira alimenta o índice individual. Invalidar o cache conserva a última lista disponível.
- **Filtros:** o cliente agrupa mudanças rápidas, preserva resultados em cache para o mesmo filtro e repete automaticamente consultas recusadas ou ainda em atualização. Respostas de filtros antigos não substituem o filtro atual.
- **Amigos:** a resposta usa resultados locais/parciais; buscas de contatos e perfis rodam em segundo plano, com até quatro leitores por consulta. O comparativo acompanha a atualização.
- **Tempo de espera:** AsyncRequest limita a espera do cliente. A chamada já iniciada pode continuar no servidor, mas não mantém aquela tentativa da interface indefinidamente suspensa.
- **Comandos de modo:** recebem requestId, confirmação correspondente e deduplicação. Consultas de estado usam RemoteEvent e continuam enquanto o estado inicial não chega. Uma atualização não relacionada deixa de confirmar um pedido diferente.
- **Cenário:** o payload informa explicitamente a modalidade; a tela conserva um pedido recebido antes da replicação do atributo de modo. Foram adicionados indicadores da fase, peças recebidas/esperadas e duração, sem retirar as verificações de piso e geometria.
- **Perfis:** erros de abertura sem perfil carregado podem ser repetidos, com intervalo crescente até 30 segundos. Registros não lidos continuam protegidos contra sobrescrita.
- **Bootstrap:** falhas de serviços opcionais são registradas por serviço e não impedem a prontidão dos serviços principais.
- **Áudio:** CombatFeedbackAudio aguarda ModeScope e SniperZoom, corrigindo a falha de inicialização encontrada no segundo Play.

A configuração `CareerCutoverApproved` foi preservada. Não foi ativada uma migração de dados persistentes como efeito colateral destas correções.

## Estatísticas próprias de partida

O novo `MatchStats` mantém registros por modalidade e rodada, separados da progressão e da carreira. A identidade do participante é o UserId do jogador ou o identificador estável de time/posição do bot.

O servidor registra dano válido, eliminações, mortes, assistências e objetivos. A morte é resolvida uma única vez por Humanoid. Participantes diferentes do autor da eliminação recebem assistência quando contribuíram com dano válido nos dez segundos anteriores. Dano aliado, dano a si próprio, alvos de treino e créditos de uma rodada anterior não geram essas assistências.

Não foram criadas recompensas de XP por assistência. Os mecanismos anteriores de progressão permanecem responsáveis pelas suas próprias recompensas.

| Modalidade | Informações do placar |
| --- | --- |
| Conflito | Eliminações, assistências, mortes, capturas, devoluções de bandeira e dano |
| Arena | Eliminações, assistências, mortes e dano |
| Get Out | Computadores concluídos, resgates, aprisionamentos e fugas; estado no layout amplo |

No Get Out, os registros são atualizados nos eventos autoritativos de computador concluído, resgate, aprisionamento e fuga. Essa integração foi compilada; o modo permanece com o acesso planejado configurado anteriormente e não foi exercitado em uma partida nesta tarefa.

## Apresentação do placar

- Conflito: **Time A/Azul à esquerda e Time B/Vermelho à direita**, com classificação e estatísticas por equipe.
- Get Out: sobreviventes à esquerda e besta à direita.
- Arena: classificação individual, coerente com o modo sem equipes.
- Em telas amplas, as estatísticas aparecem em colunas.
- Em telas estreitas, cada lado usa linhas compactas, com estatísticas abaixo do nome. Os times continuam lado a lado e possuem rolagem vertical independente.
- A interface também pode solicitar o estado atual do placar, além de receber o envio periódico.

## Elenco e identidade dos bots

Os modelos dos bots permanecem durante a rodada. Após uma morte, o mesmo Model reaparece; o Humanoid e o equipamento são renovados, conservando nome, avatar, identificador de participante e estatísticas.

Os bots que cedem vaga a humanos ficam guardados durante aquela rodada. Se uma vaga voltar a abrir, o participante retorna com sua identidade e seus registros. O elenco é encerrado na limpeza da rodada.

A escolha do elenco evita repetir UserIds e usernames e exclui todos os jogadores presentes. A chegada de um humano cuja identidade tenha sido usada por um bot provoca a substituição daquela identidade, que fica fixa a partir daí. Essa exceção evita manter um bot representando uma pessoa que acabou de entrar.

O nome passa a usar **`username (AI)`**, incluindo placar, identificação do personagem, kill feed e avisos de bandeira. Na falta de um avatar remoto, a variação de cores por posição garante diferenciação visual. Os nomes de fallback são únicos dentro do elenco.

## Contorno

`CharacterOutlines` aplica o mesmo mecanismo de contorno a jogadores e bots. O contorno usa a cor do time e profundidade Occluded. O serviço não depende do estado de ADS ou da assistência de mira, portanto esses estados não o desligam.

## Validação efetiva

### Fontes e fixtures

- **26 fontes finais compiladas** pelo compilador Luau disponível no Studio.
- Conteúdo conferido entre as fontes finais, o DataModel e os arquivos locais.
- **70 verificações em três fixtures isoladas**, repetidas com as fontes finais:
  - 14 de estatísticas: kill/morte única, assistência, dano, persistência entre vidas, objetivos, exclusão de treino/friendly fire e isolamento de rodada.
  - 46 de identidades e ranking: elenco único, exclusão de humanos, estabilidade, chegada de um humano representado e resposta por cache com backend sintético lento.
  - 10 de protocolo: confirmação correspondente, revisão antiga, repetição e requestId inválido.
- O backend sintético aguardava 0,5 segundo por consulta de classificação e 0,25 segundo por nome; os callbacks responderam a partir do cache sem aguardar essas operações. Isso valida o contrato, não mede a latência de produção.
- `git diff --check` passou, respeitando CRLF.

### Play local

- Bootstrap atingiu Pronto; serviços opcionais reportaram prontidão; personagem e progressão carregaram.
- Pedido de entrada no Conflito foi confirmado; entrada local observada em aproximadamente 0,24 s.
- Retorno ao lobby observado em aproximadamente 0,41 s; entrada na Arena em aproximadamente 0,10 s.
- Esses tempos são observações de sessões locais e não são promessas de desempenho.
- A barreira do mapa confirmou 1.363/1.363 peças, com fase ready e duração observada de aproximadamente 5,04 s.
- Placar real retornou 12 participantes, separados em dois grupos de seis, incluindo assistências e dano produzidos pelo combate dos bots.
- Os onze bots ativos tinham usernames e UserIds únicos, sem utilizar a conta do jogador presente.
- Um bot foi morto em uma fixture de Play: reapareceu vivo no mesmo Model, com Humanoid novo, mesmo nome/avatar e morte contabilizada uma vez.
- O contorno permaneceu habilitado antes, durante e depois da alternância dos atributos de ADS e assistência. Não foi uma validação física com controle ou tela de toque.
- Após a correção de dependências de áudio, uma nova inicialização carregou os três sons de feedback, lobby e progressão, sem a falha ModeScope observada anteriormente.

### Inspeção visual

Foi usada a skill `rbx-device-simulator-lua`:

- Windows médio: viewport observado 1365 × 768, placar amplo com times lado a lado e colunas.
- iPhone 17 Pro em paisagem: viewport útil observado 749 × 381, DeviceSafeInsets e linhas compactas com números visíveis.
- O projeto está configurado como LandscapeSensor; não foram realizados testes de orientação retrato.
- A largura da coluna de posição recebeu um ajuste final para evitar reticências; foi compilada e sincronizada.
- Uma tentativa posterior de fixture visual fora da modalidade não abriu o placar por bloqueio de contexto; não foi usada como evidência de validação. A evidência visual acima veio das partidas reais de Play.
- Simulador desligado ao encerrar; Studio em Edit.

## Limites e pendências

- **Sem teste em servidor publicado.** A correção foi aplicada e validada localmente; o incidente de produção ainda precisa ser reavaliado depois de uma publicação autorizada.
- Consultas reais a OrderedDataStore, throttling, concorrência entre servidores e recuperação de reservas reais não foram exercitadas. O Studio continua usando armazenamento em memória e indisponibilidade explícita do ranking global.
- Não houve teste com dois jogadores reais. A exclusão de amigos/jogadores e a chegada de humano representado foram verificadas com fixtures de identidade.
- A integração estatística de Get Out não teve validação em partida.
- Controle, toque físico e aparência do contorno em diferentes aparelhos ainda precisam de avaliação.
- Erros de ativos de áudio sem permissão/arquivados e do plugin GUIEditor continuam aparecendo no console; não foram introduzidos por estas alterações.
- Não foi ativada a migração da carreira nem alterada a configuração de teleporte.

## Artefatos

Diretório de trabalho e evidências:

`C:\Users\Kauziin\Documents\ChatGPT\Crossgrounds\artifacts\correcoes-servidor-2026-11-20`

Contém fontes anteriores e finais, mapeamento para o repositório, fixtures reproduzíveis, resultados e manifesto de integridade. O Estado de desenvolvimento existente foi atualizado.

