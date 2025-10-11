// Sistema de Interface de Empréstimos
let currentBank = null;
let loanConfig = null;
let playerData = null;

// Eventos NUI
window.addEventListener('message', function(event) {
    const data = event.data;
    
    switch(data.action) {
        case 'openBankMenu':
            openBankMenu(data.bank, data.config);
            break;
        case 'closeBankMenu':
            closeBankMenu();
            break;
        case 'updateLoanData':
            updateLoanData(data.data);
            break;
    }
});

// Abrir menu do banco
function openBankMenu(bank, config) {
    currentBank = bank;
    loanConfig = config;
    
    document.getElementById('bankName').textContent = bank.name;
    document.getElementById('bankCode').textContent = bank.bank_code;
    
    document.getElementById('app').style.display = 'block';
    document.body.style.overflow = 'hidden';
    
    // Solicitar dados do jogador
    fetch(`https://${GetParentResourceName()}/requestLoanData`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({})
    });
    
    updateBankOffers();
}

// Fechar menu
function closeBankMenu() {
    document.getElementById('app').style.display = 'none';
    document.body.style.overflow = 'auto';
    
    fetch(`https://${GetParentResourceName()}/closeBankMenu`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({})
    });
}

// Navegação por abas
document.addEventListener('DOMContentLoaded', function() {
    const navTabs = document.querySelectorAll('.nav-tab');
    const tabPanels = document.querySelectorAll('.tab-panel');
    
    navTabs.forEach(tab => {
        tab.addEventListener('click', function() {
            const tabName = this.dataset.tab;
            
            // Remover classe ativa de todas as abas
            navTabs.forEach(t => t.classList.remove('active'));
            tabPanels.forEach(p => p.classList.remove('active'));
            
            // Adicionar classe ativa à aba clicada
            this.classList.add('active');
            document.getElementById(tabName).classList.add('active');
        });
    });
    
    // Event listeners para formulário
    document.getElementById('loanType').addEventListener('change', updateLoanTypeFields);
    document.getElementById('loanAmount').addEventListener('input', updateSimulation);
    document.getElementById('loanTerm').addEventListener('change', updateSimulation);
    
    // Event listeners para calculadora
    document.getElementById('calcAmount').addEventListener('input', calculateLoan);
    document.getElementById('calcRate').addEventListener('input', calculateLoan);
    document.getElementById('calcTerm').addEventListener('input', calculateLoan);
});

// Atualizar campos baseado no tipo de empréstimo
function updateLoanTypeFields() {
    const loanType = document.getElementById('loanType').value;
    const termSelect = document.getElementById('loanTerm');
    
    // Limpar opções de prazo
    termSelect.innerHTML = '<option value="">Selecione o prazo</option>';
    
    // Esconder todos os campos condicionais
    document.querySelectorAll('.conditional-fields').forEach(field => {
        field.style.display = 'none';
    });
    
    if (!loanType || !loanConfig) return;
    
    const typeConfig = loanConfig.loan_types[loanType];
    if (!typeConfig) return;
    
    // Adicionar opções de prazo
    const maxTerm = typeConfig.max_term;
    for (let months = 12; months <= maxTerm; months += 12) {
        const option = document.createElement('option');
        option.value = months;
        option.textContent = `${months} meses (${months/12} anos)`;
        termSelect.appendChild(option);
    }
    
    // Mostrar campos específicos
    if (loanType === 'mortgage') {
        document.getElementById('mortgageFields').style.display = 'block';
    } else if (loanType === 'vehicle') {
        document.getElementById('vehicleFields').style.display = 'block';
    } else if (loanType === 'business') {
        document.getElementById('businessFields').style.display = 'block';
    }
    
    updateSimulation();
}

// Atualizar simulação de empréstimo
function updateSimulation() {
    const loanType = document.getElementById('loanType').value;
    const amount = parseFloat(document.getElementById('loanAmount').value);
    const termMonths = parseInt(document.getElementById('loanTerm').value);
    
    if (!loanType || !amount || !termMonths || !currentBank || !loanConfig) {
        clearSimulation();
        return;
    }
    
    // Encontrar banco atual
    const bank = loanConfig.banks.find(b => b.code === currentBank.bank_code);
    if (!bank) return;
    
    const interestRate = bank.interest_rates[loanType];
    const monthlyRate = interestRate / 12;
    
    // Calcular prestação mensal
    const monthlyPayment = amount * (monthlyRate * Math.pow(1 + monthlyRate, termMonths)) / (Math.pow(1 + monthlyRate, termMonths) - 1);
    const totalPayment = monthlyPayment * termMonths;
    const totalInterest = totalPayment - amount;
    
    // Atualizar interface
    document.getElementById('simInterestRate').textContent = `${(interestRate * 100).toFixed(2)}%`;
    document.getElementById('simMonthlyPayment').textContent = `€${monthlyPayment.toFixed(2)}`;
    document.getElementById('simTotalPayment').textContent = `€${totalPayment.toFixed(2)}`;
    document.getElementById('simTotalInterest').textContent = `€${totalInterest.toFixed(2)}`;
}

// Limpar simulação
function clearSimulation() {
    document.getElementById('simInterestRate').textContent = '-';
    document.getElementById('simMonthlyPayment').textContent = '€-';
    document.getElementById('simTotalPayment').textContent = '€-';
    document.getElementById('simTotalInterest').textContent = '€-';
}

// Submeter pedido de empréstimo
function submitLoanApplication() {
    const formData = {
        bank_code: currentBank.bank_code,
        loan_type: document.getElementById('loanType').value,
        amount: parseFloat(document.getElementById('loanAmount').value),
        term_months: parseInt(document.getElementById('loanTerm').value),
        purpose: document.getElementById('loanPurpose').value
    };
    
    // Validações
    if (!formData.loan_type) {
        showNotification('Selecione o tipo de empréstimo', 'error');
        return;
    }
    
    if (!formData.amount || formData.amount < 1000) {
        showNotification('Valor mínimo de €1.000', 'error');
        return;
    }
    
    if (!formData.term_months) {
        showNotification('Selecione o prazo do empréstimo', 'error');
        return;
    }
    
    // Adicionar campos específicos
    if (formData.loan_type === 'mortgage') {
        const propertyValue = parseFloat(document.getElementById('propertyValue').value);
        if (propertyValue) {
            formData.collateral_type = 'property';
            formData.collateral_value = propertyValue;
        }
    } else if (formData.loan_type === 'vehicle') {
        const vehicleValue = parseFloat(document.getElementById('vehicleValue').value);
        if (vehicleValue) {
            formData.collateral_type = 'vehicle';
            formData.collateral_value = vehicleValue;
        }
    } else if (formData.loan_type === 'business') {
        formData.business_type = document.getElementById('businessType').value;
    }
    
    fetch(`https://${GetParentResourceName()}/submitLoanApplication`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(formData)
    });
    
    showNotification('Pedido submetido! Aguarde a análise...', 'success');
    clearLoanForm();
}

// Limpar formulário
function clearLoanForm() {
    document.getElementById('loanType').value = '';
    document.getElementById('loanAmount').value = '';
    document.getElementById('loanTerm').innerHTML = '<option value="">Selecione o prazo</option>';
    document.getElementById('loanPurpose').value = '';
    
    // Limpar campos específicos
    document.getElementById('propertyValue').value = '';
    document.getElementById('vehicleValue').value = '';
    document.getElementById('businessType').value = '';
    
    // Esconder campos condicionais
    document.querySelectorAll('.conditional-fields').forEach(field => {
        field.style.display = 'none';
    });
    
    clearSimulation();
}

// Atualizar dados do jogador
function updateLoanData(data) {
    playerData = data;
    
    // Atualizar credit score
    document.getElementById('creditScore').textContent = data.credit_score;
    document.getElementById('creditRating').textContent = data.credit_rating;
    
    const scorePercentage = (data.credit_score / 850) * 100;
    document.getElementById('scoreFill').style.width = `${scorePercentage}%`;
    
    // Atualizar resumo de empréstimos
    const activeLoans = data.loans.filter(loan => loan.status === 'active');
    const totalDebt = activeLoans.reduce((sum, loan) => sum + loan.remaining_balance, 0);
    const monthlyPayment = activeLoans.reduce((sum, loan) => sum + loan.monthly_payment, 0);
    
    document.getElementById('activeLoans').textContent = activeLoans.length;
    document.getElementById('totalDebt').textContent = `€${totalDebt.toFixed(2)}`;
    document.getElementById('monthlyPayment').textContent = `€${monthlyPayment.toFixed(2)}`;
    
    // Atualizar lista de empréstimos
    updateLoansList(data.loans);
}

// Atualizar lista de empréstimos
function updateLoansList(loans) {
    const container = document.getElementById('loansList');
    
    if (!loans || loans.length === 0) {
        container.innerHTML = '<p style="text-align: center; color: #cccccc;">Ainda não tem empréstimos.</p>';
        return;
    }
    
    container.innerHTML = loans.map(loan => `
        <div class="loan-card">
            <div class="loan-header">
                <span class="loan-type">${getLoanTypeName(loan.loan_type)}</span>
                <span class="loan-status ${loan.status}">${getLoanStatusName(loan.status)}</span>
            </div>
            <div class="loan-details">
                <div class="loan-detail">
                    <span class="label">Banco:</span>
                    <span class="value">${loan.bank_name}</span>
                </div>
                <div class="loan-detail">
                    <span class="label">Valor Original:</span>
                    <span class="value">€${loan.principal.toFixed(2)}</span>
                </div>
                <div class="loan-detail">
                    <span class="label">Saldo Devedor:</span>
                    <span class="value">€${loan.remaining_balance.toFixed(2)}</span>
                </div>
                <div class="loan-detail">
                    <span class="label">Prestação Mensal:</span>
                    <span class="value">€${loan.monthly_payment.toFixed(2)}</span>
                </div>
                <div class="loan-detail">
                    <span class="label">Taxa de Juro:</span>
                    <span class="value">${(loan.interest_rate * 100).toFixed(2)}%</span>
                </div>
                <div class="loan-detail">
                    <span class="label">Pagamentos:</span>
                    <span class="value">${loan.payments_made}/${loan.term_months}</span>
                </div>
            </div>
            ${loan.status === 'active' ? `
                <div class="loan-actions">
                    <button class="btn-primary btn-small" onclick="makeManualPayment('${loan.loan_id}')">
                        <i class="fas fa-credit-card"></i> Pagar Prestação
                    </button>
                    <button class="btn-secondary btn-small" onclick="earlyRepayment('${loan.loan_id}')">
                        <i class="fas fa-money-bill-wave"></i> Liquidar
                    </button>
                </div>
            ` : ''}
        </div>
    `).join('');
}

// Obter nome do tipo de empréstimo
function getLoanTypeName(type) {
    const names = {
        personal: 'Crédito Pessoal',
        mortgage: 'Crédito Habitação',
        business: 'Crédito Empresarial',
        vehicle: 'Crédito Automóvel'
    };
    return names[type] || type;
}

// Obter nome do status
function getLoanStatusName(status) {
    const names = {
        active: 'Ativo',
        paid_off: 'Pago',
        default: 'Incumprimento'
    };
    return names[status] || status;
}

// Pagamento manual
function makeManualPayment(loanId) {
    fetch(`https://${GetParentResourceName()}/manualPayment`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ loanId })
    });
}

// Liquidação antecipada
function earlyRepayment(loanId) {
    if (confirm('Tem certeza que deseja liquidar este empréstimo antecipadamente? Será cobrada uma comissão de 0.5%.')) {
        fetch(`https://${GetParentResourceName()}/earlyRepayment`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ loanId })
        });
    }
}

// Calculadora de empréstimos
function calculateLoan() {
    const amount = parseFloat(document.getElementById('calcAmount').value);
    const rate = parseFloat(document.getElementById('calcRate').value) / 100;
    const years = parseFloat(document.getElementById('calcTerm').value);
    
    if (!amount || !rate || !years) return;
    
    const months = years * 12;
    const monthlyRate = rate / 12;
    const monthlyPayment = amount * (monthlyRate * Math.pow(1 + monthlyRate, months)) / (Math.pow(1 + monthlyRate, months) - 1);
    const totalPayment = monthlyPayment * months;
    const totalInterest = totalPayment - amount;
    
    document.getElementById('calcResults').innerHTML = `
        <h3><i class="fas fa-chart-bar"></i> Resultados da Simulação</h3>
        <div class="simulation-result">
            <div class="sim-item">
                <span>Prestação Mensal:</span>
                <span>€${monthlyPayment.toFixed(2)}</span>
            </div>
            <div class="sim-item">
                <span>Total a Pagar:</span>
                <span>€${totalPayment.toFixed(2)}</span>
            </div>
            <div class="sim-item">
                <span>Total de Juros:</span>
                <span>€${totalInterest.toFixed(2)}</span>
            </div>
            <div class="sim-item">
                <span>% de Juros:</span>
                <span>${((totalInterest / amount) * 100).toFixed(2)}%</span>
            </div>
        </div>
    `;
}

// Atualizar ofertas do banco
function updateBankOffers() {
    if (!currentBank || !loanConfig) return;
    
    const bank = loanConfig.banks.find(b => b.code === currentBank.bank_code);
    if (!bank) return;
    
    const offers = [
        {
            title: 'Taxa Especial Crédito Pessoal',
            description: `A partir de ${(bank.interest_rates.personal * 100).toFixed(2)}% TAN`,
            icon: 'fas fa-percentage'
        },
        {
            title: 'Crédito Habitação',
            description: `Taxa fixa desde ${(bank.interest_rates.mortgage * 100).toFixed(2)}%`,
            icon: 'fas fa-home'
        },
        {
            title: 'Apoio Empresarial',
            description: `Financiamento até €${bank.max_amounts.business.toLocaleString()}`,
            icon: 'fas fa-briefcase'
        }
    ];
    
    document.getElementById('bankOffers').innerHTML = offers.map(offer => `
        <div style="display: flex; align-items: center; gap: 15px; padding: 10px; margin-bottom: 10px; background: rgba(255, 215, 0, 0.1); border-radius: 8px;">
            <i class="${offer.icon}" style="color: #ffd700; font-size: 20px;"></i>
            <div>
                <div style="font-weight: bold; color: #ffd700;">${offer.title}</div>
                <div style="color: #cccccc; font-size: 12px;">${offer.description}</div>
            </div>
        </div>
    `).join('');
}

// Mostrar notificação
function showNotification(message, type) {
    // Esta função seria implementada para mostrar notificações no jogo
    console.log(`${type.toUpperCase()}: ${message}`);
}

// Fechar menu com ESC
document.addEventListener('keydown', function(event) {
    if (event.key === 'Escape') {
        closeBankMenu();
    }
});

// Obter nome do recurso pai (para fetch)
function GetParentResourceName() {
    return window.location.hostname === '' ? 'pt-banking-loans' : window.location.hostname;
}