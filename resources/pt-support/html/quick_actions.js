window.addEventListener('DOMContentLoaded', function() {
  document.getElementById('btn-bug').onclick = function() {
    fetch('https://pt-support/quickAction', {method: 'POST', body: JSON.stringify({action: 'bug'})});
  };
  document.getElementById('btn-ajuda').onclick = function() {
    fetch('https://pt-support/quickAction', {method: 'POST', body: JSON.stringify({action: 'ajuda'})});
  };
  document.getElementById('btn-stuck').onclick = function() {
    fetch('https://pt-support/quickAction', {method: 'POST', body: JSON.stringify({action: 'stuck'})});
  };
});