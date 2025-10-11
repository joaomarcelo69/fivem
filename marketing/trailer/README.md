# Trailer Promo Kit

Este kit ajuda a capturar e editar um vídeo de promoção do servidor, destacando as funcionalidades e inovações implementadas.

## O que inclui
- Recurso `pt-trailer-capture` para trajetórias de câmara cinematográficas e bandas pretas (overlay).
- Roteiro/Narração (PT-PT) e lista de planos (shot list).
- Ficheiro de legendas .srt e dicas de edição.
- Script opcional `render_teaser.sh` com ffmpeg para montar um teaser rápido.

## Passos de captura
1. Entre no servidor com permissões de admin (grupo `admin`).
2. Opcional: ative o modo FPS `/fps` para reduzir carga gráfica antes de capturar.
3. Inicie a captura para todos:
   - Comando no servidor/console: `trailer_start`
   - Para um ID específico: `trailer_start <id>`
4. Alternar overlay (bandas pretas) no cliente: `/trailer_overlay`.
5. Parar a captura: `/trailer_stop`.

Sugestão: Use ferramentas de captura como OBS (1080p/60fps, CQP 18-22, cor Rec.709). Grave 15–30s por plano.

## Edição
- Adicione cortes curtos (1–2s) com música dinâmica e sons do jogo.
- Sobreponha textos curtos conforme `on_screen_text.md`.
- Use o `render_teaser.sh` para uma montagem rápida (necessita ffmpeg instalado).

## Lista de recursos a destacar
- Anti-cheat avançado (deteção, rate limit, IP cooldown, bloqueio de explosões) com logs no Discord.
- Auto-heal e Health Monitor do servidor (verificações DB e auto-restart).
- Painel de Administração (NUI) e logs centralizados.
- Sistema de Backup seguro e Hot Reload com proteções.
- Guardião de Inventário e Anti-dupe.
- Anti-cheat ML (padrões anómalos) e detetores cliente.
- Otimizações do Cliente e modo `/fps`.
- Recursos PT: Polícia, Hospital, Comércio, Habitação, Mobiliário, Atividades, Logística, Multas, Fisco, Velocímetros, Portagens, Placas, Documentos de Veículos e mais.

## Dicas de captação
- Evite HUD (o recurso já oculta durante a captura).
- Capture em horários com luz favorável (manhã/tarde) ou use `vMenu/timecycle` se disponível.
- Inclua ação: perseguições, EMS em operação, comércio a funcionar, interação no Burgershot, etc.

## Render rápido (opcional)
```bash
./render_teaser.sh
```
Gera `output/trailer_teaser.mp4` (1080p60) a partir dos clipes em `clips/`.
