window.addEventListener('message', function(event) {
  if (event.data.action === 'abrirMenu') abrirMenu();
});

function abrirMenu() {
  document.getElementById('sushi-menu').style.display = 'block';
  const cozinhaDiv = document.getElementById('cozinha');
  cozinhaDiv.innerHTML = '<b>Cozinhar</b><br>' +
    '<button class="menu-btn" onclick="cozinhar(\'sushi\')">Sushi</button>' +
    '<button class="menu-btn" onclick="cozinhar(\'sashimi\')">Sashimi</button>' +
    '<button class="menu-btn" onclick="cozinhar(\'tempura\')">Tempura</button>';
  const servicoDiv = document.getElementById('servico');
  servicoDiv.innerHTML = '<b>Servir Cliente</b><br>' +
    '<input id="prato" placeholder="Prato (ex: sushi)"> <input id="targetId" placeholder="ID do Cliente" type="number">' +
    '<button class="menu-btn" onclick="servir()">Servir</button>';
}

function cozinhar(nome) {
  fetch('https://pt-sushitime/cozinhar', {method: 'POST', body: JSON.stringify({nome})});
}
function servir() {
  const nome = document.getElementById('prato').value;
  const targetId = parseInt(document.getElementById('targetId').value);
  if(nome && targetId) fetch('https://pt-sushitime/servir', {method: 'POST', body: JSON.stringify({nome, targetId})});
}
document.getElementById('fechar').onclick = function() {
  fetch('https://pt-sushitime/fecharMenu', {method: 'POST'});
  document.getElementById('sushi-menu').style.display = 'none';
};
document.getElementById('sushi-menu').style.display = 'none';
