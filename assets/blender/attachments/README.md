# Montagens de acessórios

O inventário em `assembly.json` descreve 47 acessórios montados pelo Studio sobre a primeira arma compatível. Não inclui vértices, imagens ou arquivos renderizáveis. As conversões de disparo da AUG e Sykov não têm geometria separada. O Studio recusou a leitura das 98 malhas por falta de permissão.

Cada registro informa arma, encaixe, nome e peças visíveis. Cada entrada de `parts` contém, em ordem, nome, MeshId, componentes de CFrame (posição em studs e matriz de rotação 3 × 3 por linhas), dimensões XYZ em studs, cor RGB hexadecimal, TextureID e classe. As coordenadas usam os eixos do Roblox. Para Blender, a conversão de posição é (X, −Z, Y). Use os originais autorizados para recuperar geometria e materiais.
