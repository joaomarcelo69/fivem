window.addEventListener('DOMContentLoaded', function() {
  document.getElementById('btn-advogado').onclick = function() {
    fetch('https://pt-justice/quickAction', {method: 'POST', body: JSON.stringify({action: 'advogado'})});
  };
  document.getElementById('btn-juiz').onclick = function() {
    fetch('https://pt-justice/quickAction', {method: 'POST', body: JSON.stringify({action: 'juiz'})});
  };
  document.getElementById('btn-caso-rapido').onclick = function() {
    fetch('https://pt-justice/quickAction', {method: 'POST', body: JSON.stringify({action: 'caso_rapido'})});
  };
});