window.addEventListener('message', function(event) {
  if (event.data.action === 'abrirMenu') abrirMenu();
});

function abrirMenu() {
  document.getElementById('bs-menu').style.display = 'block';
  const cozinhaDiv = document.getElementById('cozinha');
  cozinhaDiv.innerHTML = '<b>Cozinhar</b><br>' +
    '<button class="menu-btn" onclick="cozinhar(\'burger\')">Hambúrguer</button>' +
    '<button class="menu-btn" onclick="cozinhar(\'batatas\')">Batatas Fritas</button>' +
    '<button class="menu-btn" onclick="cozinhar(\'sumo\')">Sumo de Laranja</button>';
  const servicoDiv = document.getElementById('servico');
  servicoDiv.innerHTML = '<b>Servir Cliente</b><br>' +
    '<input id="prato" placeholder="Prato (ex: burger)"> <input id="targetId" placeholder="ID do Cliente" type="number">' +
    '<button class="menu-btn" onclick="servir()">Servir</button>';
}

function cozinhar(nome) {
  fetch('https://pt-burgershot/cozinhar', {method: 'POST', body: JSON.stringify({nome})});
}
function servir() {
  const nome = document.getElementById('prato').value;
  const targetId = parseInt(document.getElementById('targetId').value);
  if(nome && targetId) fetch('https://pt-burgershot/servir', {method: 'POST', body: JSON.stringify({nome, targetId})});
}
document.getElementById('fechar').onclick = function() {
  fetch('https://pt-burgershot/fecharMenu', {method: 'POST'});
  document.getElementById('bs-menu').style.display = 'none';
};
document.getElementById('bs-menu').style.display = 'none';
