StartMenuConfig = StartMenuConfig or {}

StartMenuConfig.defaults = {
    title = 'Lusitano Roleplay',
    subtitle = 'Portugal em cada detalhe.',
    tagline = 'Economia nacional autêntica, serviços públicos e empregos portugueses.',
    accent = '#f6b73c',
    background = 'gradient',
    reopenKey = 'F1',
    highlights = {
        'Multi-personagem com progressão persistente.',
        'Tesouraria nacional, IRS e juros bancários.',
        'PSP, GNR, Bombeiros, INEM e dezenas de carreiras civis.'
    },
    buttons = {
        {
            id = 'enter',
            label = 'Entrar na Cidade',
            description = 'Inicie a sessão com o personagem ativo.',
            action = 'enter',
            emphasis = true
        },
        {
            id = 'discord',
            label = 'Comunidade Discord',
            description = 'Copiar convite para partilhar com os amigos.',
            action = 'copy',
            value = 'https://discord.gg/lusitano'
        },
        {
            id = 'voz',
            label = 'Configurar Voz',
            description = 'Abra o painel /voz para ajustar rádios e volumes.',
            action = 'command',
            value = '/voz'
        },
        {
            id = 'ajuda',
            label = 'Guia RP e Regras',
            description = 'Mostra o guia /ajuda e recorda as regras principais.',
            action = 'command',
            value = '/ajuda'
        }
    }
}
