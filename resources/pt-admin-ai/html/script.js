// Sistema de Interface ARIA
let currentSession = null;
let currentResponse = null;

// Eventos NUI
window.addEventListener('message', function(event) {
    const data = event.data;
    
    switch(data.action) {
        case 'showResponse':
            showResponse(data.response);
            break;
        case 'closeInterface':
            closeInterface();
            break;
    }
});

// Mostrar resposta da ARIA
function showResponse(response) {
    currentResponse = response;
    document.getElementById('app').style.display = 'block';
    
    // Limpar mensagens anteriores
    const messagesContainer = document.getElementById('messagesContainer');
    messagesContainer.innerHTML = '';
    
    // Configurar informações da sessão
    if (response.analysis) {
        document.getElementById('sessionId').textContent = `Sessão: ${response.analysis.session_id || 'N/A'}`;
        updateConfidenceMeter(response.analysis.confidence || 0);
    }
    
    document.getElementById('timestamp').textContent = new Date().toLocaleTimeString('pt-PT');
    
    // Mostrar indicador de processamento inicialmente
    if (response.type === 'greeting') {
        showProcessingIndicator();
        
        // Adicionar mensagem de cumprimento após delay
        setTimeout(() => {
            hideProcessingIndicator();
            addMessage(response.message, 'aria');
            
            // Mostrar indicador de typing
            showTypingIndicator();
            
            // Continuar com análise
            setTimeout(() => {
                hideTypingIndicator();
                processResponseType(response);
            }, 2000);
        }, 1500);
    } else {
        processResponseType(response);
    }
}

// Processar diferentes tipos de resposta
function processResponseType(response) {
    switch(response.type) {
        case 'working':
            addMessage(response.message, 'aria');
            showTypingIndicator();
            break;
            
        case 'success':
            addMessage(response.message, 'aria');
            if (response.auto_resolved) {
                addMessage("✅ O problema foi resolvido automaticamente! Se tudo estiver funcionando corretamente, pode fechar esta janela.", 'aria');
                showActionButtons(['resolved', 'not_working']);
            }
            break;
            
        case 'escalation':
            addMessage(response.message, 'aria');
            addMessage("📋 Um ticket foi criado e um administrador será notificado. O seu problema será tratado o mais rápido possível.", 'aria');
            showActionButtons(['close']);
            break;
            
        case 'information':
            addMessage(response.message, 'aria');
            if (response.helpful_tips) {
                showHelpfulTips(response.analysis?.problem_type);
            }
            showActionButtons(['resolved', 'admin_help']);
            break;
            
        default:
            addMessage(response.message || "Como posso ajudar?", 'aria');
            showActionButtons(['admin_help']);
    }
}

// Adicionar mensagem à conversa
function addMessage(text, sender) {
    const messagesContainer = document.getElementById('messagesContainer');
    
    const messageDiv = document.createElement('div');
    messageDiv.className = `message ${sender}`;
    
    const contentDiv = document.createElement('div');
    contentDiv.className = 'message-content';
    contentDiv.textContent = text;
    
    const timeDiv = document.createElement('div');
    timeDiv.className = 'message-time';
    timeDiv.textContent = new Date().toLocaleTimeString('pt-PT');
    
    messageDiv.appendChild(contentDiv);
    messageDiv.appendChild(timeDiv);
    messagesContainer.appendChild(messageDiv);
    
    // Scroll para baixo
    messagesContainer.scrollTop = messagesContainer.scrollHeight;
}

// Mostrar indicador de typing
function showTypingIndicator() {
    const messagesContainer = document.getElementById('messagesContainer');
    
    const typingDiv = document.createElement('div');
    typingDiv.className = 'typing-indicator';
    typingDiv.id = 'typingIndicator';
    
    typingDiv.innerHTML = `
        <i class="fas fa-robot"></i>
        <span>ARIA está a escrever</span>
        <div class="typing-dots">
            <div class="typing-dot"></div>
            <div class="typing-dot"></div>
            <div class="typing-dot"></div>
        </div>
    `;
    
    messagesContainer.appendChild(typingDiv);
    messagesContainer.scrollTop = messagesContainer.scrollHeight;
}

// Esconder indicador de typing
function hideTypingIndicator() {
    const indicator = document.getElementById('typingIndicator');
    if (indicator) {
        indicator.remove();
    }
}

// Mostrar indicador de processamento
function showProcessingIndicator() {
    document.getElementById('processingIndicator').style.display = 'flex';
}

// Esconder indicador de processamento
function hideProcessingIndicator() {
    document.getElementById('processingIndicator').style.display = 'none';
}

// Mostrar botões de ação
function showActionButtons(buttons) {
    const actionsArea = document.getElementById('actionsArea');
    const actionButtons = actionsArea.querySelector('.action-buttons');
    
    actionButtons.innerHTML = '';
    
    if (buttons.includes('resolved')) {
        const btn = document.createElement('button');
        btn.className = 'action-btn success';
        btn.onclick = markResolved;
        btn.innerHTML = '<i class="fas fa-check"></i> Problema Resolvido';
        actionButtons.appendChild(btn);
    }
    
    if (buttons.includes('admin_help')) {
        const btn = document.createElement('button');
        btn.className = 'action-btn warning';
        btn.onclick = requestAdminHelp;
        btn.innerHTML = '<i class="fas fa-user-tie"></i> Falar com Admin';
        actionButtons.appendChild(btn);
    }
    
    if (buttons.includes('not_working')) {
        const btn = document.createElement('button');
        btn.className = 'action-btn danger';
        btn.onclick = reportFalsePositive;
        btn.innerHTML = '<i class="fas fa-exclamation-triangle"></i> Não Funcionou';
        actionButtons.appendChild(btn);
    }
    
    if (buttons.includes('close')) {
        const btn = document.createElement('button');
        btn.className = 'action-btn success';
        btn.onclick = closeInterface;
        btn.innerHTML = '<i class="fas fa-times"></i> Fechar';
        actionButtons.appendChild(btn);
    }
    
    actionsArea.style.display = 'block';
}

// Mostrar dicas úteis
function showHelpfulTips(problemType) {
    const infoPanel = document.getElementById('infoPanel');
    const tipsContent = document.getElementById('tipsContent');
    
    const tips = {
        stuck: [
            "Use /unstuck se disponível no servidor",
            "Tente entrar e sair de um veículo",
            "Verifique se não está em área restrita",
            "Contacte admin se persistir"
        ],
        vehicle: [
            "Verifique a garagem mais próxima",
            "Contacte a seguradora do veículo",
            "Verifique se não foi apreendido",
            "Use o GPS para localizar"
        ],
        inventory: [
            "Tente relogar no servidor",
            "Verifique se não excedeu o peso",
            "Aguarde alguns segundos",
            "Evite ações rápidas repetidas"
        ],
        money: [
            "Verifique saldo no ATM",
            "Confirme transações no banco",
            "Aguarde sincronização",
            "Contacte admin se discrepância"
        ],
        job: [
            "Certifique-se que está em duty",
            "Verifique localização de trabalho",
            "Confirme requisitos do trabalho",
            "Tente sair e entrar em duty"
        ]
    };
    
    if (tips[problemType]) {
        tipsContent.innerHTML = tips[problemType].map(tip => 
            `<div class="tip-item"><i class="fas fa-lightbulb"></i> ${tip}</div>`
        ).join('');
        
        infoPanel.style.display = 'block';
    }
}

// Atualizar medidor de confiança
function updateConfidenceMeter(confidence) {
    const fill = document.getElementById('confidenceFill');
    const text = document.getElementById('confidenceText');
    
    const percentage = Math.round(confidence * 100);
    fill.style.width = `${percentage}%`;
    text.textContent = `${percentage}%`;
}

// Ações dos botões
function markResolved() {
    addMessage("Obrigado! O problema foi resolvido.", 'user');
    addMessage("🎉 Excelente! Fico feliz por ter conseguido ajudar. Se precisar de mais alguma coisa, estarei aqui!", 'aria');
    
    fetch(`https://${GetParentResourceName()}/markResolved`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ 
            sessionId: currentResponse?.session_id || 'unknown',
            resolved: true 
        })
    });
    
    setTimeout(() => {
        closeInterface();
    }, 3000);
}

function requestAdminHelp() {
    document.getElementById('escalationModal').style.display = 'flex';
}

function reportFalsePositive() {
    addMessage("O problema não foi resolvido.", 'user');
    addMessage("😔 Peço desculpa por não ter conseguido resolver. Vou escalar isto para um administrador humano que poderá ajudar melhor.", 'aria');
    
    fetch(`https://${GetParentResourceName()}/reportFalsePositive`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ 
            sessionId: currentResponse?.session_id || 'unknown'
        })
    });
    
    setTimeout(() => {
        addMessage("📋 Um administrador foi notificado e irá contactá-lo em breve.", 'aria');
        showActionButtons(['close']);
    }, 2000);
}

function closeInterface() {
    document.getElementById('app').style.display = 'none';
    
    fetch(`https://${GetParentResourceName()}/closeInterface`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({})
    });
}

// Modal de escalação
function closeEscalationModal() {
    document.getElementById('escalationModal').style.display = 'none';
}

function submitEscalation() {
    const reason = document.getElementById('escalationReason').value.trim();
    
    if (!reason) {
        alert('Por favor, descreva o problema.');
        return;
    }
    
    addMessage(`Preciso de ajuda adicional: ${reason}`, 'user');
    addMessage("📨 Compreendo. Vou encaminhar o seu pedido com esta informação adicional para um administrador humano.", 'aria');
    
    fetch(`https://${GetParentResourceName()}/requestAdminHelp`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ 
            sessionId: currentResponse?.session_id || 'unknown',
            reason: reason
        })
    });
    
    closeEscalationModal();
    
    setTimeout(() => {
        addMessage("✅ O seu pedido foi enviado. Um administrador irá contactá-lo em breve.", 'aria');
        showActionButtons(['close']);
    }, 2000);
}

// Fechar com ESC
document.addEventListener('keydown', function(event) {
    if (event.key === 'Escape') {
        closeInterface();
    }
});

// Obter nome do recurso pai
function GetParentResourceName() {
    return window.location.hostname === '' ? 'pt-admin-ai' : window.location.hostname;
}

// Animação de entrada
function animateEntry() {
    const container = document.querySelector('.aria-container');
    container.style.animation = 'slideIn 0.5s ease-out';
}

// Efeitos sonoros (se suportado)
function playSound(type) {
    // Placeholder para efeitos sonoros futuros
    switch(type) {
        case 'notification':
            // Som de notificação
            break;
        case 'success':
            // Som de sucesso
            break;
        case 'error':
            // Som de erro
            break;
    }
}