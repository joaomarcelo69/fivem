window.addEventListener('message', function(event) {
  if (event.data.status) {
    document.getElementById('status').innerText = event.data.status;
  }
});