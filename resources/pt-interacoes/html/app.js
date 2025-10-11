window.addEventListener('message', function(event) {
  if (event.data.action === 'abrirMenu') {
    abrirMenu(event.data.animacoes);
  }
});

function abrirMenu(animacoes) {
  document.getElementById('menu').style.display = 'block';
  const animacoesDiv = document.getElementById('animacoes');
  animacoesDiv.innerHTML = '';
  animacoes.forEach(function(anim, idx) {
    const btn = document.createElement('button');
    btn.className = 'anim-btn';
    btn.innerText = anim.label + (anim.key ? ' ['+anim.key+']' : '');
    btn.onclick = function() {
      fetch('https://pt-interacoes/anim', {method: 'POST', body: JSON.stringify({index: idx})});
    };
    animacoesDiv.appendChild(btn);
  });
}

document.getElementById('fechar').onclick = function() {
  fetch('https://pt-interacoes/fecharMenu', {method: 'POST'});
  document.getElementById('menu').style.display = 'none';
};

document.getElementById('menu').style.display = 'none';
