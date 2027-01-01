-- Fotos de assets/maps importadas para os cards da tela Jogar.
local Presentation = {}

Presentation.Order = { "ctf", "arena", "duels", "get_out", "radar", "tower_defense", "tycoon", "roguelike" }
Presentation.Cards = {
    radar = {
        Name="No radar", Stage="3 IDEIAS", Subtitle="Tower Defense, Tycoon e Roguelike",
    },
    tower_defense = {
        Name="Tower Defense", Stage="PLANEJADO", Subtitle="Construa torres para conter ondas de inimigos.",
        Note="Defesa clássica com torres e estruturas. A perspectiva do mapa ainda está em estudo.",
    },
    tycoon = {
        Name="Tycoon", Stage="CONCEITO", Subtitle="Construa, produza e expanda o seu negócio.",
        Note="Uma experiência de crescimento econômico. O tema e as formas de produção ainda estão em aberto.",
    },
    roguelike = {
        Name="Roguelike", Stage="ESPECULAÇÃO", Subtitle="Experimente novas combinações a cada tentativa.",
        Note="Uma ideia para partidas com caminhos de habilidades e melhorias combináveis. Ainda sem previsão de desenvolvimento.",
    },
    arena = {
        Subtitle = "Elimine rivais com pistolas e volte à ação.",
        Image = "rbxassetid://102765073742237",
        Symbol = "Swords",
    },
    ctf = {
        Subtitle = "Roube a bandeira e volte à sua base.",
        Image = "rbxassetid://101619043843471",
        Symbol = "Flag",
    },
    duels = {
        Subtitle = "Enfrente outro jogador em um duelo.",
        Image = "rbxassetid://125480821363582",
        Symbol = "Crosshair",
    },
    get_out = {
        Subtitle = "Ative os computadores e escape da Besta.",
        Image = "rbxassetid://126566346004931",
        Symbol = "Escape",
        UnavailableLabel = "Protótipo",
    },
}

return Presentation
