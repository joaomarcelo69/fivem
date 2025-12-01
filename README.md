# RP Lusitano — Servidor FiveM focado em roleplay português

Este repositório oferece uma base pronta para criar o servidor RP português mais completo possível sem depender de frameworks externos. A stack inclui identidade civil, economia automática, estatutos sociais (fome/sede/stress), serviços de emergência com mecânicas próprias e um sistema de despachos inspirado no 112.

## Destaques do projeto

- **Núcleo modular (`[core]/rp_core`)** com gestão de identidade, empregos, salários, notificações e exportações simples para outros recursos.
- **Economia nacional inspirada em Portugal** com retenção de IRS progressivo, contribuições para Segurança Social, taxa municipal e juros bancários com bónus de poupança.
- **Serviços de emergência portugueses**:
  - `[jobs]/psp`: patrulha da Polícia de Segurança Pública com fardamento, pedidos de reforço e coimas progressivas via `/psp_multar`.
  - `[jobs]/gnr`: patrulhas rurais com barreiras rodoviárias, zonas dedicadas e pedidos de apoio entre militares.
  - `[jobs]/bombeiros`: combate a incêndios com frota urbana, auto-escada e VFCI, despachos manuais/automáticos, hidrantes funcionais e encerramento de ocorrências.
  - `[jobs]/pj`: investigação criminal com cenas de crime configuradas, recolha de vestígios e entrega no laboratório forense.
  - `[jobs]/inem`: profissionais INEM com kits médicos, tratamentos configuráveis e comunicações de serviço.
- **Serviços municipais e logística**: `[jobs]/limpeza_urbana` introduz rotas de higiene urbana com contentores dinamicamente recompensados e `[jobs]/logistica_abastecimento` cria cadeias de abastecimento para o `[systems]/comercio`, incluindo manifestos, reposição automática e retorno à base.
- **Construção civil especializada**: `[jobs]/construcao` oferece contratos dinâmicos (briefing, armações, betonagem, auditoria) com frota pesada — betoneiras, escavadoras, basculantes e manipuladores telescópicos — configurável via `/obra_viatura`.
- **Sistema de despacho (`[systems]/dispatch`)** com chamadas /112, partilha automática de coordenadas, waypoint e comando de resposta para PSP/INEM.
- **Rede de empregos públicos e privados** (PSP, GNR, PJ, INEM, Bombeiros, serviços municipais, logística nacional, tribunais, fiscalização económica, etc.) com suplementos configuráveis por profissão.
- **Inventário lusitano leve (`[systems]/inventory`)** com UI moderna em português, categorias configuráveis, efeitos sobre fome/sede/stress e comandos administrativos para staff.
- **Status sociais imersivos** (fome, sede e stress) com avisos configuráveis e sincronização constante.
- **Mensagens de boas-vindas** adaptadas a Portugal e guias para comandos essenciais.
- **Menu inicial estilizado** (`[local]/startmenu`) com destaque para as principais funcionalidades lusitanas, botões rápidos para `/voz`, `/ajuda` e convite Discord, além do atalho `F1` reconfigurável.
- **Multi-personagem configurável** com até três slots persistentes por cidadão, comandos dedicados e sincronização automática por slot.
- **Controlo de piscas nacionais** com atalhos configuráveis no `RPConfig.Controls.Indicators` e notificações em português sempre que ativa os sinais.
- **Anticheat reforçado** (`[systems]/anticheat`) que vigia godmode, teletransporte suspeito, invisibilidade, noclip, aceleração extrema, armas/modelos proibidos e eventos blacklisted, com expulsão e logs centralizados.
- **Scripts utilitários** para descarregar artefactos oficiais e iniciar o servidor rapidamente.
- **Persistência MySQL (`oxmysql`)** garantindo que identidades, finanças, inventários, propriedades e negócios sobrevivem a reinícios.
- **Integração de voz (`[systems]/voice`)** preparada para `pma-voice`, com rádios por profissão portuguesa, comando `/voz` e `/radio` para sintonias dedicadas.
- **Economia imobiliária e comercial** com `[systems]/habitacao` (compra de casas, IMI, armazém residencial) e `[systems]/comercio` (lojas nacionais com stock dinâmico, impostos e registos de vendas).
- **Imersão cultural portuguesa** com `[local]/ambiente_pt`, que difunde anúncios locais, reforça a paisagem sonora nacional e oferece hotspots para iguarias como pastéis de nata, francesinhas e água do Luso.

## Estrutura

```
.
├── README.md
├── resources
│   ├── [core]
│   │   └── rp_core
│   │       ├── client
│   │       ├── server
│   │       ├── shared
│   │       ├── config.lua
│   │       └── fxmanifest.lua
│   ├── [jobs]
│   │   ├── bombeiros
│   │   ├── escola_conducao
│   │   ├── gnr
│   │   ├── inem
│   │   ├── limpeza_urbana
│   │   ├── logistica_abastecimento
│   │   ├── construcao
│   │   ├── pj
│   │   └── psp
│   ├── [local]
│   │   ├── startmenu
│   │   ├── ambiente_pt
│   │   └── welcome
│   └── [systems]
│       ├── comercio
│       ├── dispatch
│       ├── habitacao
│       ├── inventory
│       ├── anticheat
│       └── voice
├── resources.cfg
├── scripts
│   ├── download_artifact.sh
│   └── start.sh
├── sql
│   └── schema.sql
└── server.cfg
```

## Pré-requisitos

1. **Artefactos do FiveM** — Faça download da build recomendada em [runtime.fivem.net](https://runtime.fivem.net/artifacts/fivem/).
2. **Dependências**:
   - Linux: `screen`, `xz-utils`, `curl`, `unzip`
   - Windows: [Visual C++ Redistributable](https://learn.microsoft.com/cpp/windows/latest-supported-vc-redist) e PowerShell (para executar os scripts Bash utilize Git Bash ou WSL)
   - Recursos adicionais: [`oxmysql`](https://github.com/overextended/oxmysql) e [`pma-voice`](https://github.com/AvarianKnight/pma-voice)
3. **Chave de licença Cfx.re** — Gere em [keymaster.fivem.net](https://keymaster.fivem.net/) e atualize `sv_licenseKey` no `server.cfg`.

## Configuração rápida

1. **Baixe os artefactos**
   ```bash
   ./scripts/download_artifact.sh linux ~/fivem-artifacts
   ```
   Ajuste o segundo parâmetro para o diretório onde quer extrair.

2. **Copie o template**
   - Mova `server.cfg`, `resources.cfg` e a pasta `resources` para a raiz dos artefactos.

3. **Inicie o servidor**
   ```bash
   ./scripts/start.sh ~/fivem-artifacts FXServer
   ```
   Substitua os caminhos conforme sua instalação.

4. **Verificação rápida**
   - Antes de entrar no jogo, pode correr um smoke test leve para confirmar a estrutura:
     ```bash
     ./scripts/smoke_test.sh
     ```
   - O script valida a sintaxe dos utilitários de arranque e confirma que todos os recursos têm um `fxmanifest.lua` pronto a ser lido pelo FiveM.

5. **Personalize as permissões**
   - Atualize os `identifier.steam` no `server.cfg` para os administradores da sua staff.
   - Ajuste os grupos ACE listados em `RPConfig.Permissions.managementGroups` conforme necessário.

### Como "sacar e testar" rapidamente

Se quiser apenas descarregar a base e validá-la rápido num ambiente local ou noutro servidor:

1. Clone o repositório: `git clone https://github.com/<o-seu-utilizador>/fivem.git && cd fivem`.
2. Instale as dependências mencionadas em Pré-requisitos (artefactos FiveM, `oxmysql` e `pma-voice`).
3. Importe `sql/schema.sql` na sua base de dados.
4. Gere um pacote limpo para levar para outro servidor/máquina de testes:
   - `./scripts/package_release.sh` cria um `fivem_release_<timestamp>.zip` sem pastas de backup nem metadados git.
5. Para testar localmente, execute `./scripts/start.sh` (ou rode `./scripts/smoke_test.sh` primeiro para uma verificação rápida).

> Dica: o ZIP gerado inclui os recursos e configs necessários; basta descompactar no destino, preencher `sv_licenseKey` e `mysql_connection_string` no `server.cfg` e arrancar.

## Persistência MySQL e voz profissional

1. **Instale `oxmysql` e `pma-voice`** nas pastas `resources/oxmysql` e `resources/pma-voice` (utilize os repositórios oficiais linkados em Pré-requisitos).
2. **Importe o esquema** `sql/schema.sql` na base de dados MySQL que pretende usar para o servidor.
3. **Ajuste a conexão** substituindo `mysql://utilizador:senha@127.0.0.1:3306/rp_lusitano` no `server.cfg` pelos dados reais da sua instância.
4. **Verifique as ensures** — `server.cfg` já ativa `oxmysql` e `pma-voice` antes de `exec resources.cfg`, que por sua vez inicia `[systems]/voice`, `[systems]/habitacao` e `[systems]/comercio` após o núcleo.
5. **Confirme as permissões de voz** (TeamSpeak/Mumble) e distribua o ficheiro de voz FiveM aos jogadores, se aplicável.

## Comandos chave in-game

| Comando | Descrição |
|---------|-----------|
| `/identidade <nome> <apelido>` | Regista documentos e desbloqueia pagamento de salários. |
| `/documentos` | Exibe identificação completa do personagem. |
| `/personagens` | Lista os slots de personagem disponíveis e destaca o ativo atual. |
| `/novopersonagem <nome> <apelido>` | Cria um novo personagem no próximo slot livre (máx. 3). |
| `/usarpersonagem <slot>` | Troca para o personagem guardado no slot indicado e sincroniza estado, inventário e finanças. |
| `/empregos` | Lista os códigos e etiquetas de todas as profissões portuguesas disponíveis. |
| `/dartrabalho <id> <job>` | (Admin) Atribui emprego suportado pelo núcleo. |
| `/joblocais` | Mostra onde estão o cacifo e a garagem do emprego atual, com IDs de viaturas disponíveis. |
| `/jobkit` | Levanta o kit de itens e identificação profissional no cacifo do posto. |
| `/jobviatura [id]` | Requisita a viatura de serviço configurada para o emprego atual quando estiver na garagem do posto. |
| `/inventario` | Abre o inventário leve em português (atalho padrão: tecla **I**). |
| `/112 <mensagem>` | Contacta PSP/INEM e partilha a localização. |
| `/responder <detalhes>` | PSP/INEM sinalizam que estão a caminho. |
| `/instrutor_servico` | Alterna o estado de serviço dos instrutores de condução e controla o instrutor virtual. |
| `/instrutor_aula <id>` | Inicia uma aula prática guiada para o ID indicado. |
| `/instrutor_cancelar <id>` | Cancela a aula em curso de um formando. |
| `/instrutor_viatura` | Requisita a viatura de instrução oficial com dupla travagem. |
| `/psp_servico` | Alterna estado de serviço da PSP, aplica uniforme e armamento. |
| `/psp_reforcos <mensagem>` | Solicita reforços para agentes de serviço. |
| `/psp_multar <id> <valor> <motivo>` | Aplica coimas progressivas a cidadãos, creditando automaticamente a tesouraria. |
| `/gnr_servico` | Liga/desliga o serviço da GNR com atribuição de patrulhas e viatura. |
| `/gnr_patrulha` | Recebe o próximo perímetro rural para vigiar. |
| `/gnr_barreira` | Coloca barreiras rodoviárias no local atual do militar. |
| `/gnr_reforcos <mensagem>` | Pede apoio a todas as unidades GNR em serviço. |
| `/inem_servico` | Alterna estado de serviço do INEM e repõe kits. |
| `/inem_tratar <id>` | Usa um kit médico para estabilizar outro jogador. |
| `/inem_restock` | Reabastece kits médicos no hospital. |
| `/bombeiros_servico` | Inicia ou encerra o turno no quartel de bombeiros. |
| `/bombeiros_viatura <id>` | Seleciona VLCI, auto-escada, VFCI ou resgate quando em serviço. |
| `/bombeiros_alerta <descrição>` | Regista ocorrência e envia waypoint aos bombeiros ativos. |
| `/bombeiros_reabastecer` | Reabastece a viatura no hidrante mais próximo. |
| `/bombeiros_encerrar` | Marca a ocorrência como resolvida e informa as guarnições. |
| `/limpeza_servico` | Alterna o turno da higiene urbana e disponibiliza a viatura municipal. |
| `/limpeza_rota` | Solicita uma nova rota de contentores para recolha. |
| `/logistica_servico` | Inicia ou termina o turno de camionista logístico. |
| `/logistica_manifesto` | Gera um manifesto com loja, carga e destino, abrindo a entrega. |
| `/obra_servico` | Ativa ou encerra o turno da construção civil com contratos progressivos. |
| `/obra_viatura [id]` | Lista e atribui os equipamentos técnicos configurados para a obra. |
| `/pj_servico` | Ativa o serviço na Polícia Judiciária e equipa o investigador. |
| `/pj_briefing` | Recebe a próxima cena de crime a investigar. |
| `/pj_recolher` | Recolhe vestígios na cena atribuída (requer kit de investigação). |
| `/pj_laboratorio` | Entrega evidências embaladas no laboratório forense para registo. |
| `/relaxar` | Reduz o stress atual em 15 pontos. |
| `/tesouraria` | (Admin) Mostra o relatório da tesouraria com IRS, Segurança Social e fundos municipais acumulados. |
| `/daritem <id> <item> [quantidade]` | (Admin) Entrega itens definidos em `RPConfig.Inventory` a um jogador. |
| `/limparitem <id> <slot>` | (Admin) Remove um slot específico do inventário de um jogador. |
| `/adm_tp <id>` | (Admin) Teletransporta-se até ao jogador indicado. |
| `/adm_trazer <id>` | (Admin) Transporta o jogador selecionado para a sua posição. |
| `/adm_reanimar <id>` | (Admin) Reanima o alvo, restaura status e remove efeitos negativos. |
| `/adm_anuncio <mensagem>` | (Admin) Difunde um anúncio global assinado pela staff. |
| `/adm_expulsar <id> [motivo]` | (Admin) Expulsa o jogador e regista o motivo apresentado. |
| `/adm_dinheiro <id> <quantia> [money\|bank]` | (Admin) Credita (valor positivo) ou retira (valor negativo) fundos da carteira/conta. |
| `/voz` | Alterna entre modos de proximidade (sussurro, conversa, projeção) usando `pma-voice`. |
| `/radio [rede]` | Liga/desliga a rádio profissional e permite forçar uma frequência específica do `VoiceConfig.jobRadios`. |
| `/casas` | Lista os imóveis disponíveis, preços e estado. |
| `/comprarcasa <id>` | Compra o imóvel indicado caso tenha fundos e a propriedade esteja livre. |
| `/minhacasa` | Mostra os imóveis do jogador com a próxima data de IMI. |
| `/pagarimposto <id>` | Liquida o IMI da propriedade indicada e renova a data de vencimento. |
| `/guardarimovel <id> <slot> [quantidade]` | Armazena itens do slot indicado no cofre da propriedade. |
| `/retirarimovel <id> <item> [quantidade]` | Retira itens guardados no cofre da propriedade para o inventário pessoal. |
| `/lojas` | Lista todas as lojas portuguesas configuradas. |
| `/loja <id>` | Mostra o catálogo, stock e define GPS para a loja especificada. |
| `/comprar <loja> <item> <quantidade> [metodo]` | Compra artigos das lojas oficiais debitando do banco (padrão) ou carteira. |
| `/reporstock <loja> <item> <quantidade>` | (Gestão ou camionistas) repõe stock no comércio correspondente. |

### Multi-personagem e atalhos de condução

- Ajuste o limite de slots e o tempo mínimo entre trocas em `RPConfig.Characters` (por omissão `maxSlots = 3` e `switchCooldown = 45` segundos).
- Utilize `/personagens` para listar os cidadãos registados, `/novopersonagem <nome> <apelido>` para abrir um novo slot e `/usarpersonagem <slot>` para alternar entre personagens preservando inventário, finanças e estatutos sociais.
- Os piscas utilizam `RPConfig.Controls.Indicators` para definir as teclas padrão (LEFT, RIGHT e DOWN). Os jogadores podem remapear os atalhos via menu FiveM e recebem uma dica localizada assim que entram no servidor.

## Profissões especializadas

- **PSP** — Comandos `/psp_servico`, `/psp_reforcos` e `/psp_multar` dão acesso a fardamento, rádios, pedidos de reforço e sistema de coimas que alimenta automaticamente a tesouraria nacional.
- **GNR** — Utiliza `/gnr_servico` para entrar ao turno, `/gnr_patrulha` para receber um perímetro rural, `/gnr_barreira` para erguer bloqueios e `/gnr_reforcos` para pedidos de apoio rápidos.
- **Bombeiros Sapadores** — `/bombeiros_servico` equipa a guarnição, `/bombeiros_viatura <id>` atribui VLCI, auto-escada, VFCI ou resgate, `/bombeiros_alerta` gera ocorrências (com reforço automático da central) e `/bombeiros_reabastecer` / `/bombeiros_encerrar` fecham o ciclo operativo.
- **Logística Nacional** — `/logistica_servico` gere turnos dos camionistas e `/logistica_manifesto` gera percursos com manifestos que repõem stock via `[systems]/comercio`, com pagamentos automáticos após o retorno ao depósito.
- **Construção Civil** — `/obra_servico` ativa contratos urbanos e portuários, enquanto `/obra_viatura <id>` disponibiliza betoneiras, escavadoras, camiões basculantes, plataformas e pickups fiscalizadoras consoante o posto.
- **Higiene Urbana** — `/limpeza_servico` equipa os funcionários municipais, `/limpeza_rota` define circuitos diários e cada contentor recolhido gera pagamentos e receitas municipais adicionais.
- **Polícia Judiciária** — `/pj_servico` farda o inspetor, `/pj_briefing` atribui cenas de crime, `/pj_recolher` recolhe vestígios (requer o kit especializado) e `/pj_laboratorio` converte evidências em relatórios forenses.

## Imersão cultural lusitana

- `[local]/ambiente_pt` reforça o ambiente português com anúncios sonoros (trânsito, metro, feiras e marchas populares) e hotspots alimentares que recompensam os jogadores com produtos típicos.
- Hotspots incluídos:
  - **Pastelaria de Belém**: zona de prova de pastéis de nata com galão de cortesia (-652.59, -1250.01, 11.90).
  - **Fonte do Luso**: ponto de reabastecimento de água mineral no planalto (1848.82, 3692.54, 34.27).
  - **Tasca da Francesinha**: petisco reforçado com sumo natural (-1193.42, -892.26, 13.99).
- Como usar: aproxime-se do marcador colorido, leia o prompt em português e pressione **E**. O script trata do cooldown por jogador e envia automaticamente os itens para o inventário, mantendo a experiência leve e imersiva.

## Economia inspirada em Portugal

- Tabelas de IRS progressivas já configuradas com os escalões atuais, incluindo contribuição extraordinária de solidariedade.
- Contribuições automáticas para Segurança Social (trabalhador e entidade patronal) e para o Fundo de Desemprego.
- Taxa municipal configurável que financia os cofres locais para projetos RP.
- Suplementos/abonos por emprego com opção de serem tributados ou isentos para simular benefícios reais.
- Juros bancários periódicos com bónus de poupança para quem mantiver saldo elevado.
- Tesouraria partilhada consultável pela staff através de `/tesouraria`, facilitando auditorias RP.

## Inventário lusitano leve

O recurso `[systems]/inventory` acrescenta um inventário leve, totalmente localizado em português de Portugal e pensado para funcionar até em máquinas modestas.

- **UI responsiva** com resumo de peso/slots, grelha de itens rica em metadados e legenda dinâmica das categorias definidas em `RPConfig.Inventory.Categories`.
- **Ícones contextuais** gerados automaticamente (água, pastel de nata, rádio, tecnologia, etc.) para distinguir itens mesmo que não existam assets personalizados na pasta `ui`.
- **Catálogo personalizável** em `RPConfig.Inventory.Items`, incluindo peso, efeitos sobre fome/sede/stress, descrições, ícones simbólicos e marcações de itens únicos.
- **Interações rápidas**: `Usar` aplica efeitos (por exemplo, reduzir stress ou saciar sede) e sincroniza os status no `rp_core`; `Largar` remove uma quantidade escolhida através do campo numérico.
- **Comandos administrativos** (`/daritem` e `/limparitem`) permitem dar suporte a eventos RP, entregas de emergência ou correção de inventários bugados.
- **Exportações Lua** (`exports['inventory']:AddItem`, `RemoveItem`, `GetInventory`, `HasItem`) para ligar lojas, crafting e missões personalizados ao mesmo sistema.

## Voz portuguesa com rádios profissionais

- O recurso `[systems]/voice` integra-se com [`pma-voice`](https://github.com/AvarianKnight/pma-voice) e permite alternar entre modos de proximidade (`/voz`).
- Frequências de rádio automáticas por profissão (PSP, GNR, INEM, Bombeiros, instrutores, camionistas e serviços municipais) com possibilidade de forçar canais via `/radio`.
- Mensagens de feedback em português e integração com o `chat` padrão para avisar quando o recurso de voz está operacional ou em falta.
- A configuração das frequências pode ser ajustada em `resources/[systems]/voice/config.lua`.

## Menu inicial lusitano

- `[local]/startmenu` apresenta um painel estilizado com destaque para empregos, economia nacional e botões de ação rápida (Entrar na Cidade, `/voz`, `/ajuda`, convite Discord).
- O menu abre automaticamente no primeiro spawn e pode ser reaberto com o comando `/menu_inicial` (mapeado por defeito para `F1`).
- Personalize títulos, subtítulos, destaques, cores, botões e atalho no `RPConfig.UI.StartMenu`; valores adicionais podem ser definidos em `resources/[local]/startmenu/config.lua`.
- Pressionar `ESC` fecha o menu sem executar ações e os botões exibem toasts informativos sem afetar o desempenho do cliente.

## Segurança e anticheat

- `[systems]/anticheat` vigia em tempo real godmode, teletransporte não autorizado, invisibilidade prolongada, noclip acima dos limites, aceleração extrema de veículos, armas e modelos proibidos e explosões indesejadas. Eventos externos (por exemplo `esx_ambulancejob:revive`) são interceptados e o proprietário é sinalizado.
- Ajuste o comportamento em `RPConfig.Security.AntiCheat`: além das opções anteriores, configure `teleportDistance`, `teleportGrace`, `detectInvisible`, `noclipSpeed`, `noclipHeight`, `vehicleAcceleration.maxDelta`, `modelBlacklist`, `monitorWeaponGive`, `blockClearTasks` e `blacklistedEvents` para endurecer a fiscalização.
- As sinalizações são impressas na consola do servidor e disparam o evento `rp_core:logSecurity`; quando `kickOnFlag` está ativo o jogador é removido com a mensagem definida, caso contrário recebe uma notificação em português.

## Habitação portuguesa persistente

- `[systems]/habitacao` liga-se ao MySQL para gravar compras, IMI e armazéns residenciais por cidadão.
- Comandos `/casas`, `/comprarcasa`, `/minhacasa` e `/pagarimposto` espelham o ciclo imobiliário nacional, com due dates semanais e contribuição municipal automática.
- Cofres por propriedade permitem guardar e recuperar itens com verificação de proximidade (`/guardarimovel`, `/retirarimovel`).
- Todos os movimentos são persistidos em `rp_property_ownership` e `rp_property_payments`, permitindo auditorias RP.

## Comércio nacional dinâmico

- `[systems]/comercio` disponibiliza lojas portuguesas (mercado, pastelaria e tecnologia) com stock inicial, limites de reabastecimento e impostos configuráveis.
- Os jogadores compram via `/comprar <loja> <item> <quantidade>`; o sistema debita impostos para o tesouro municipal/central e regista a venda na base de dados.
- `/lojas` e `/loja <id>` ajudam a localizar estabelecimentos e consultar o inventário, definindo automaticamente o GPS.
- Staff ou camionistas podem repor mercadorias com `/reporstock`, alimentando roleplay de logística e abastecimento.

## Escola de condução interativa

- O recurso `[jobs]/escola_conducao` adiciona a Escola de Condução Nacional com NPC instrutor localizado em -826.45, -1335.32.
- Instrutores com o emprego `instrutor_conducao` entram ao serviço com `/instrutor_servico`, iniciam aulas com `/instrutor_aula`, cancelam com `/instrutor_cancelar` e requisitam viaturas através de `/instrutor_viatura`.
- Sempre que não existem instrutores humanos em serviço, o NPC do IMT assume as aulas práticas e guia os alunos com notificações em português.
- O percurso da aula é configurável em `resources/[jobs]/escola_conducao/config.lua`, permitindo ajustar instruções, raios de validação e pontos RP.

## Comboios de Portugal operacionais

- `[jobs]/comboios` ativa três linhas ferroviárias (Linha do Norte, Linha Urbana e Linha Turística Atlântica) com spawn automático de locomotivas e carruagens em modo `CreateMissionTrain`.
- Maquinistas com o emprego `comboios` entram ao serviço via `/comboios_servico`, escolhem um percurso com `/comboios_linha [id]` (sem argumento é escolhida uma linha aleatória) e podem cancelar com `/comboios_cancelar`.
- Cada linha define paragens com tempos de escala e velocidade de cruzeiro; o condutor abranda, atende a estação com `E` e o servidor valida a ordem das paragens antes de pagar o salário + bónus de conclusão.
- Configure spawn, velocidade e tempos de paragem em `resources/[jobs]/comboios/config.lua`; notificações e mensagens estão localizadas no `rp_core` para manter a experiência portuguesa.

## Frota municipal de limpeza urbana

- `[jobs]/limpeza_urbana` fornece agora uma frota dedicada a cada função: recolha RSU pesada (`rsu`), recolha seletiva multimaterial (`seletiva`) e varredoura urbana ecológica (`varredoura`).
- Os trabalhadores entram ao serviço com `/limpeza_servico` e podem escolher a viatura adequada ao turno com `/limpeza_viatura <id>`. Sem argumento, o comando lista as opções disponíveis para o posto atual.
- Cada veículo aplica automaticamente pinturas municipais, extras e matrículas personalizadas para distinguir recolha seletiva, lavagem e equipas de varredura.

## Hubs de emprego e viaturas portuguesas

- O bloco `RPConfig.JobSites` centraliza postos, cacifos e garagens para PSP, GNR, PJ, INEM, bombeiros, higiene urbana, logística, escola de condução, construção civil e Comboios de Portugal.
- Use `/joblocais` para lembrar onde fica o cacifo/garagem do emprego ativo, `/jobkit` para receber crachá, rádio e ferramentas e `/jobviatura [id]` para levantar a viatura oficial no ponto certo.
- Cada hub aplica cores, extras e matrículas temáticas (ex.: `PSP`, `GNR`, `INEM`, `OBRA`, `LOG`) e fornece itens alinhados com o sector: kits médicos para emergência, manifestos de carga para camionistas, manuais do IMT para instrutores ou passes CP para maquinistas.

### Categorias e itens de exemplo

| Categoria | Itens de exemplo | Impacto RP |
|-----------|------------------|------------|
| Consumíveis | Água do Luso, Sandes de Francesinha, Café Bica | Gerem fome/sede/stress e oferecem informação nutricional detalhada. |
| Saúde | Kit de Primeiros Socorros, Desfibrilhador Portátil | Equipamento médico para PSP/INEM com validade e homologação nacional. |
| Documentos | Cartão de Cidadão, Carta de Condução | Objetos únicos que identificam o jogador e suportam controlos policiais. |
| Ferramentas | Ferramenta Multi-serviço, Kit de Manutenção Rodoviária | Apoiam trabalhos urbanos, logística e manutenção rodoviária. |
| Tecnologia | Tablet Empresarial, Smartphone 5G, Rádio TETRA | Facilitam operações administrativas, logística e comunicações seguras. |

## Catálogo de empregos portugueses

Os empregos foram pensados para cobrir instituições e setores típicos em Portugal. Utilize `/empregos` para consultar esta lista in-game e combine com `/dartrabalho`.

### Segurança, justiça e emergência

| Job | Etiqueta | Notas RP |
|-----|----------|----------|
| `psp` | Polícia de Segurança Pública | Patrulha urbana, controlo de trânsito, resposta a ocorrências 112. |
| `gnr` | Guarda Nacional Republicana | Segurança rural, fiscalização rodoviária e proteção ambiental. |
| `pj` | Polícia Judiciária | Investigação criminal especializada e operações encobertas. |
| `bombeiros` | Bombeiros Sapadores | Combate a incêndios urbanos, resgates e desencarceramentos. |
| `inem` | INEM | Emergência médica pré-hospitalar com transporte e tratamento no local. |
| `marinha` | Marinha Portuguesa | Busca e salvamento marítimo, patrulha costeira e exercícios navais. |
| `forcas_armadas` | Exército Português | Logística militar, apoio a proteção civil e missões de treino. |
| `seguranca_privada` | Segurança Privada | Proteção de eventos, rondas a património e transporte de valores. |
| `tribunal` | Tribunal Judicial | Juízes e oficiais que gerem audiências e despachos judiciais. |
| `advocacia` | Ordem dos Advogados | Defesa jurídica, pareceres e acompanhamento de processos. |
| `asae` | Autoridade de Segurança Alimentar e Económica | Fiscalização económica, alimentar e sanitária. |
| `aima` | Agência para a Integração, Migrações e Asilo | Processos de imigração, acolhimento e controlo documental. |

### Serviços públicos e económicos

| Job | Etiqueta | Notas RP |
|-----|----------|----------|
| `finanças` | Autoridade Tributária | Cobrança de impostos, auditorias e combate à evasão fiscal. |
| `camara` | Câmara Municipal | Licenciamentos urbanos, obras municipais e atendimento ao munícipe. |
| `energia` | Operador Energético Nacional | Manutenção de rede elétrica, reparação de avarias e ligações. |
| `telecom` | Operador de Telecomunicações | Instalação de fibra, manutenção de antenas e suporte técnico. |
| `turismo` | Turismo de Portugal | Promoção regional, tours guiados e dinamização cultural. |
| `industria` | Parque Industrial Nacional | Cadeias de produção, autopeças e logística fabril. |

### Transportes e logística

| Job | Etiqueta | Notas RP |
|-----|----------|----------|
| `taxi` | Táxis de Lisboa | Serviço de transporte licenciado com tarifário regulado. |
| `instrutor_conducao` | Escola de Condução Nacional | Aulas práticas, exames simulados e avaliação com instrutor ou NPC. |
| `comboios` | Comboios de Portugal | Operação ferroviária nacional com linhas urbanas, turísticas e de longa distância. |
| `metro` | Metro de Lisboa | Operação do metropolitano e manutenção da infraestrutura. |
| `camionista` | Logística Nacional de Abastecimentos | Distribui mercadorias para lojas, oficinas e empresas RP. |
| `portuaria` | Autoridade Portuária | Gestão de docas, fiscalização de cargas e coordenação de navios. |
| `ctt` | CTT - Correios de Portugal | Distribuição postal, encomendas e balcões de atendimento. |

### Serviços urbanos e comércio

| Job | Etiqueta | Notas RP |
|-----|----------|----------|
| `lixeiro` | Serviços de Higiene Urbana | Limpeza de ruas, recolha de resíduos e lavagens programadas. |
| `limpezas` | Serviço de Limpezas | Equipa doméstica e de escritórios para manutenção diária. |
| `restauracao` | Rede de Restauração | Cafés, pastelarias, catering e experiências gastronómicas. |
| `hotelaria` | Hotelaria & Resorts | Receção, concierge e housekeeping em hotéis portugueses. |
| `supermercado` | Hipermercado Nacional | Reposição, caixas, talho e atendimento a clientes RP. |
| `mercearia` | Mercearia de Bairro | Comércio local com entregas porta-a-porta e apoio comunitário. |
| `padaria` | Padaria Tradicional | Forneio de pão, pastelaria e distribuição matinal. |
| `jornalista` | Agência de Notícias | Cobertura de eventos, entrevistas e reportagem local. |
| `mecanico` | Oficina Certificada | Reparações automóvel, bate-chapas e eletricidade auto. |
| `pescador` | Cooperativa de Pescas | Captura costeira, venda em lota e fornecimento a restaurantes. |

### Construção, habitação e propriedade

| Job | Etiqueta | Notas RP |
|-----|----------|----------|
| `construcao` | Construção Civil | Obras públicas, privados, utilização de guindastes e betoneiras. |
| `arquitetura` | Atelier de Arquitetura | Licenciamentos, planeamento urbano e coordenação de projetos. |
| `imobiliaria` | Mediador Imobiliário | Angariação, arrendamentos, contratos e vendas RP. |

- `[jobs]/construcao` apresenta contratos dinâmicos com inspeção de planos, montagem de armações, betonagem com betoneira dedicada e auditoria final, creditando automaticamente IRS, Segurança Social e prémios por etapa.

### Finanças e tecnologia

| Job | Etiqueta | Notas RP |
|-----|----------|----------|
| `banca` | Banca Comercial | Gestão de contas, crédito e atendimento personalizado. |
| `seguros` | Seguradora Nacional | Peritagens, simulações e apoio a sinistros. |
| `tecnologia` | Tecnologia & Software | Desenvolvimento, helpdesk e gestão de infraestrutura. |

### Saúde, educação e campo

| Job | Etiqueta | Notas RP |
|-----|----------|----------|
| `saude` | Serviço Nacional de Saúde | Médicos, enfermeiros e auxiliares hospitalares públicos. |
| `ensino` | Ministério da Educação | Professores, assistentes operacionais e direção escolar. |
| `agricultura` | Cooperativa Agrícola | Produção de hortícolas, exportação e mercados abastecedores. |
| `desempregado` | Desempregado | Subsídio social temporário enquanto procura um novo emprego. |

### Mobilidade e transportes modernos

| Job | Etiqueta | Notas RP |
|-----|----------|----------|
| `tvde` | TVDE Portugal | Transporte urbano sob chamada com avaliações de passageiros. |
| `autocarros` | Carris Metropolitana | Carreiras metropolitanas, passes e inspeção de títulos. |
| `comboios` | Comboios de Portugal | Operação ferroviária nacional, revisores e maquinistas. |
| `aviacao` | TAP Air Portugal | Tripulação de cabine, pilotos e serviços de escala. |

## Customização

- Edite `resources/[core]/rp_core/config.lua` para ajustar salários, idiomas, estatutos sociais e permissões.
- No mesmo ficheiro ajuste também as tabelas de IRS, contribuições para a Segurança Social, taxa municipal e juros bancários para refletirem a economia da sua cidade.
- Altere `resources/[jobs]/psp/config.lua` para definir armamento, colete e uniforme dos agentes.
- Amplie `INEMConfig` com itens adicionais ou integre com inventários externos.
- Adicione novos empregos exportando funções do `rp_core` (`SetPlayerJob`, `AddMoney`, `GetPlayerData`).
- Use o comando `/tesouraria` para validar se os impostos e contribuições estão a ser acumulados como esperado antes de mexer em taxas.
- Substitua os banners em `server.cfg` por URLs válidas e ajuste `sv_hostname` com o branding do seu projeto.

## Próximos passos sugeridos

- Integrar uma base de dados (ex.: MySQL) para persistir identidade, finanças e inventários.
- Ligar um sistema de voz com rádios dedicadas (ex.: mumble-voip ou pma-voice).
- Implementar scripts de inventário, habitação e comércio portugueses para expandir a economia RP.

## Referências úteis

- [Documentação oficial do FiveM](https://docs.fivem.net/)
- [Fórum Cfx.re](https://forum.cfx.re/)
- [Guia de boas práticas de roleplay](https://forum.cfx.re/c/roleplay/).

Com esta base modular, basta acrescentar scripts específicos do seu projeto para alcançar a experiência RP portuguesa mais imersiva possível.
