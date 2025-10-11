window.addEventListener('message', function(event) {
  if (event.data.action === 'abrirMenu') {
    abrirMenu(event.data.itens || []);
  }
});

function abrirMenu(itens) {
  document.getElementById('mn-menu').style.display = 'block';
  const itensDiv = document.getElementById('itens');
  itensDiv.innerHTML = '';
  (itens.length ? itens : [
    {nome: 'arma_pistola', preco: 5000, reputacao: 10},
    {nome: 'arma_smg', preco: 15000, reputacao: 30},
    {nome: 'lockpick', preco: 800, reputacao: 0},
    {nome: 'drill', preco: 3000, reputacao: 5},
    {nome: 'colete', preco: 4000, reputacao: 15}
  ]).forEach(function(item) {
    const btn = document.createElement('button');
    btn.className = 'menu-btn';
    btn.innerText = item.nome + ' ('+item.preco+'€ | Rep: '+item.reputacao+')';
    btn.onclick = function() {
      fetch('https://pt-mercado-negro/comprar', {method: 'POST', body: JSON.stringify({item: item.nome})});
    };
    itensDiv.appendChild(btn);
  });
}
document.getElementById('fechar').onclick = function() {
  fetch('https://pt-mercado-negro/fecharMenu', {method: 'POST'});
  document.getElementById('mn-menu').style.display = 'none';
};
document.getElementById('mn-menu').style.display = 'none';
