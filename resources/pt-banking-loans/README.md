# Sistema de Empréstimos Bancários Portugueses

## 🏦 Visão Geral

O **pt-banking-loans** é um sistema completo de empréstimos bancários realistas para servidores FiveM portugueses. Integra-se perfeitamente com o sistema económico existente, oferecendo uma experiência de roleplay autêntica e imersiva.

## 🌟 Funcionalidades Principais

### 💰 Tipos de Empréstimo
- **Crédito Pessoal** - Para necessidades pessoais (até €75k)
- **Crédito Habitação** - Para compra de casa (até €750k)
- **Crédito Empresarial** - Para investimento empresarial (até €300k)
- **Crédito Automóvel** - Para compra de veículos (até €120k)

### 🏪 Bancos Portugueses Reais
- **Caixa Geral de Depósitos** - Taxa desde 3.8% (habitação)
- **Millennium BCP** - Condições preferenciais para empresas
- **Santander Totta** - Melhores taxas para clientes premium
- **Novo Banco** - Flexibilidade para pequenos negócios
- **Crédito Agrícola** - Especializado em crédito rural

### 📊 Sistema de Credit Score
- **Score de 0-850** - Sistema português realista
- **5 Classificações** - Muito Fraco a Excelente
- **Histórico Completo** - Todas as mudanças registadas
- **Factores de Avaliação** - Pagamentos, utilização, antiguidade

## 🎯 Características Únicas

### ✅ Análise de Crédito Realista
- Verificação de salário mínimo
- Análise de ratio de endividamento
- Histórico de pagamentos
- Garantias e avalistas

### 💳 Pagamentos Automáticos
- Débito automático mensal
- Notificações de vencimento
- Penalizações por atraso
- Sistema de incumprimento

### 🏠 Integração Imobiliária
- Hipotecas com garantia real
- Avaliação de propriedades
- LTV até 90% do valor
- Seguros obrigatórios

### 🚗 Financiamento Automóvel
- Integração com stands
- Penhor do veículo
- Condições especiais
- Liquidação antecipada

## 📈 Interface Moderna

### 🖥️ Menu Bancário Completo
- **Visão Geral** - Credit score e resumo
- **Novo Empréstimo** - Formulário interativo
- **Meus Empréstimos** - Gestão completa
- **Simulador** - Calculadora de prestações

### 📱 Funcionalidades da Interface
- Design português elegante
- Simulação em tempo real
- Pagamentos manuais
- Liquidação antecipada

## 💼 Sistema Empresarial

### 🏢 Crédito Empresarial
- Planos de negócio obrigatórios
- Análise de viabilidade
- Garantias empresariais
- Acompanhamento de performance

### 📊 Relatórios Financeiros
- Demonstrações obrigatórias
- Certificados de dívidas
- Análise de risco
- Scoring empresarial

## 🔧 Instalação

### 1. Dependências
```lua
dependencies {
    'pt-advanced-economy',
    'qb-core',
    'oxmysql'
}
```

### 2. Base de Dados
```bash
# Executar o script SQL
mysql your_database < sql/pt_banking_loans.sql
```

### 3. Configuração
```lua
# Ajustar Config.lua conforme necessário
# Definir localizações dos bancos
# Configurar taxas de juro
```

### 4. Integração
```lua
# Adicionar ao server.cfg
ensure pt-banking-loans

# Integrar com pt-vehicle-system (opcional)
# Integrar com pt-housing (opcional)
```

## 🎮 Como Usar

### 🏛️ Acesso aos Bancos
1. Dirija-se a qualquer banco português
2. Pressione **E** para interagir
3. Aceda ao menu de empréstimos

### 📝 Pedido de Empréstimo
1. Selecione o tipo de empréstimo
2. Defina valor e prazo
3. Veja a simulação em tempo real
4. Submeta o pedido

### 💰 Gestão de Empréstimos
1. Acompanhe o seu credit score
2. Faça pagamentos manuais
3. Liquide antecipadamente
4. Monitore todas as prestações

## 🔧 Comandos

```bash
/emprestimos     # Abrir menu (perto de um banco)
/meucredito      # Ver credit score atual
```

## 🏆 Benefícios do Sistema

### Para Jogadores
- **Roleplay Autêntico** - Sistema bancário real
- **Progressão Realista** - Credit score credível
- **Flexibilidade** - Vários tipos de empréstimo
- **Transparência** - Todas as condições claras

### Para Administradores
- **Economia Equilibrada** - Taxas realistas portuguesas
- **Sistema Completo** - Integração total
- **Logs Detalhados** - Todas as transações registadas
- **Configurável** - Fácil personalização

### Para o Servidor
- **Imersão Total** - Experiência portuguesa autêntica
- **Economia Dinâmica** - Fluxo de dinheiro controlado
- **Roleplay Avançado** - Situações bancárias reais
- **Diferenciação** - Sistema único no mercado

## 📊 Estatísticas do Sistema

### 💹 Taxas de Juro Competitivas
- **Crédito Pessoal**: 7.5% - 8.9%
- **Crédito Habitação**: 3.2% - 4.2%
- **Crédito Empresarial**: 5.8% - 7.0%
- **Crédito Automóvel**: 4.8% - 6.0%

### 🏦 Condições Bancárias
- **Salário Mínimo**: €580 - €700
- **Credit Score Mínimo**: 280 - 400
- **Ratio Endividamento**: 30% - 40%
- **Prazo Máximo**: 40 anos (habitação)

## 🚀 Funcionalidades Avançadas

### 🤖 Automação Inteligente
- Processamento automático de pedidos
- Cálculo dinâmico de elegibilidade
- Notificações personalizadas
- Relatórios automáticos

### 🔐 Segurança
- Validação completa de dados
- Prevenção de exploits
- Logs de auditoria
- Backup automático

### 📈 Analytics
- Métricas de aprovação
- Performance por banco
- Análise de risco
- Trends de mercado

## 🎯 Roadmap Futuro

- ✅ Sistema base completo
- ✅ Interface moderna
- ✅ Credit score português
- 🔄 Integração com seguros
- 🔄 Cartões de crédito
- 🔄 Investimentos bancários
- 🔄 Conta poupança

## 📞 Suporte

Para suporte técnico ou dúvidas sobre implementação:
- Documentação completa incluída
- Exemplos de configuração
- Scripts de integração
- Sistema modular

---

**Desenvolvido especialmente para a comunidade portuguesa de FiveM RP** 🇵🇹