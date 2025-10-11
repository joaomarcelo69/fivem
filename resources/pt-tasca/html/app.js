window.addEventListener('message', function(event) {
  if (event.data.action === 'abrirMenu') abrirMenu();
});

function abrirMenu() {
  document.getElementById('tasca-menu').style.display = 'block';
  const cozinhaDiv = document.getElementById('cozinha');
  cozinhaDiv.innerHTML = '<b>Cozinhar</b><br>' +
    '<button class="menu-btn" onclick="cozinhar(\'bacalhau\')">Bacalhau</button>' +
    '<button class="menu-btn" onclick="cozinhar(\'caldoverde\')">Caldo Verde</button>' +
    '<button class="menu-btn" onclick="cozinhar(\'bifana\')">Bifana</button>';
  const servicoDiv = document.getElementById('servico');
  servicoDiv.innerHTML = '<b>Servir Cliente</b><br>' +
    '<input id="prato" placeholder="Prato (ex: bacalhau)"> <input id="targetId" placeholder="ID do Cliente" type="number">' +
    '<button class="menu-btn" onclick="servir()">Servir</button>';
}

function cozinhar(nome) {
  fetch('https://pt-tasca/cozinhar', {method: 'POST', body: JSON.stringify({nome})});
}
function servir() {
  const nome = document.getElementById('prato').value;
  const targetId = parseInt(document.getElementById('targetId').value);
  if(nome && targetId) fetch('https://pt-tasca/servir', {method: 'POST', body: JSON.stringify({nome, targetId})});
}
document.getElementById('fechar').onclick = function() {
  fetch('https://pt-tasca/fecharMenu', {method: 'POST'});
  document.getElementById('tasca-menu').style.display = 'none';
};
document.getElementById('tasca-menu').style.display = 'none';
