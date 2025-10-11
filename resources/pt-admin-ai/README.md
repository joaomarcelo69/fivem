# ARIA - Sistema de IA Administrativo Português

## O que é o ARIA?
O ARIA (Assistente de Roleplay e Integração Automática) é um sistema de inteligência artificial para servidores FiveM, projetado para substituir a maioria das funções administrativas humanas, reduzindo abusos de poder e automatizando a resolução de problemas comuns dos jogadores.

### Funcionalidades:
- Resolução automática de problemas frequentes (ficar preso, bugs de inventário, problemas de veículo, discrepâncias de dinheiro, etc.)
- Assistente virtual com personalidade portuguesa
- Sistema de aprendizagem: ARIA aprende com novos problemas e soluções
- Escalonamento automático para admins humanos apenas em casos críticos
- Interface moderna com animações e voz
- Totalmente integrado ao QBCore e recursos portugueses

## Como usar
1. O sistema é ativado automaticamente ao garantir o recurso `pt-admin-ai` no `server.cfg`.
2. Jogadores podem acionar o ARIA via comando `/aria` ou pelo menu de ajuda.
3. ARIA responde em português, guiando o jogador e resolvendo problemas automaticamente.
4. Em caso de falha, ARIA encaminha o caso para um admin humano com logs detalhados.

## Comandos principais
- `/aria` - Abre o menu de assistência
- `/aria reportar [problema]` - Reporta um bug ou situação
- `/aria status` - Mostra status do sistema ARIA

## Personalização
- Configurações em `config.lua` para ajustar respostas, limites de escalonamento e integração
- Interface HTML/CSS/JS em `html/` para customização visual

## Segurança
- ARIA nunca executa comandos destrutivos sem confirmação
- Logs completos de todas as ações automáticas

## Créditos
Desenvolvido para a comunidade portuguesa de RP. Revolucione a administração do seu servidor!
