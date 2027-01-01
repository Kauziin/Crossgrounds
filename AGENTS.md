# Instruções do projeto

Skip audits when working with JSONs.

## Versão obrigatória do Crossgrounds

- Após cada implementação ou correção funcional, atualize a versão exibida no jogo em `src/ReplicatedStorage/Crossgrounds/VersionInfo.luau` e no módulo correspondente do Studio, antes de testar a versão final e publicar.
- Preserve Major e Minor até uma mudança de marco. Some ao Build a quantidade de arquivos funcionais do jogo criados, alterados ou removidos na rodada. Conte cada arquivo uma vez por rodada, mesmo que tenha recebido várias edições. Não conte a alteração do próprio contador, testes externos, documentação, capturas, cópias de sincronização ou instrumentação temporária.
- Registre o cálculo e a versão no Estado de desenvolvimento. Verifique o texto do VersionHUD em Play e a igualdade do módulo no Studio e no repositório. A PlaceVersion do Roblox é independente e deve ser registrada separadamente.

## Atualização obrigatória do Estado de desenvolvimento

- Esta regra se aplica a todas as conversas deste projeto.
- Após cada implementação, correção ou alteração funcional, atualize o Estado de desenvolvimento do projeto antes de encerrar a tarefa, sem depender de um novo pedido do usuário.
- Localize e mantenha o registro existente de Estado de desenvolvimento; não crie registros paralelos quando já houver um documento ou página com essa finalidade.
- Registre o que foi implementado, a situação atual, as validações efetivamente realizadas e as pendências ou limitações relevantes. Não declare como testado ou concluído algo que ainda dependa de validação.
- Se o registro não estiver acessível ou não puder ser atualizado, informe explicitamente essa pendência ao usuário na resposta final.
