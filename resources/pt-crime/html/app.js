window.addEventListener('message', function(event) {
  if (event.data.action === 'abrirMenu') {
    abrirMenu();
  }
});

function abrirMenu() {
  document.getElementById('crime-menu').style.display = 'block';
  const orgsDiv = document.getElementById('orgs');
  orgsDiv.innerHTML = '<b>Organizações</b><br>' +
    '<button class="menu-btn" onclick="criarOrg()">Criar Organização</button>' +
    '<button class="menu-btn" onclick="entrarOrg()">Entrar Organização</button>' +
    '<button class="menu-btn" onclick="sairOrg()">Sair Organização</button>';
  const crimesDiv = document.getElementById('crimes');
  crimesDiv.innerHTML = '<b>Crimes</b><br>' +
    '<button class="menu-btn" onclick="tentarCrime(\'roubo_loja\')">Roubo a Loja</button>' +
    '<button class="menu-btn" onclick="tentarCrime(\'roubo_banco\')">Roubo a Banco</button>' +
    '<button class="menu-btn" onclick="tentarCrime(\'carjacking\')">Carjacking</button>' +
    '<button class="menu-btn" onclick="tentarCrime(\'trafico\')">Tráfico</button>' +
    '<button class="menu-btn" onclick="tentarCrime(\'assalto_cidadao\')">Assalto a Cidadão</button>' +
    '<button class="menu-btn" onclick="tentarCrime(\'furto\')">Furto</button>' +
    '<button class="menu-btn" onclick="tentarCrime(\'corrupcao\')">Corrupção</button>';
}

function criarOrg() {
  const nome = prompt('Nome da organização:');
  if (nome) fetch('https://pt-crime/criarOrg', {method: 'POST', body: JSON.stringify({nome})});
}
function entrarOrg() {
  const nome = prompt('Nome da organização:');
  if (nome) fetch('https://pt-crime/entrarOrg', {method: 'POST', body: JSON.stringify({nome})});
}
function sairOrg() {
  fetch('https://pt-crime/sairOrg', {method: 'POST'});
}
function tentarCrime(crime) {
  fetch('https://pt-crime/tentarCrime', {method: 'POST', body: JSON.stringify({crime})});
}
document.getElementById('fechar').onclick = function() {
  fetch('https://pt-crime/fecharMenu', {method: 'POST'});
  document.getElementById('crime-menu').style.display = 'none';
};
document.getElementById('crime-menu').style.display = 'none';
