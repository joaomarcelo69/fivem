window.addEventListener('message', function(event) {
    if (event.data.action === 'show') {
        document.getElementById('dashboard').style.display = 'block';
    }
    if (event.data.action === 'alert') {
        addAlert(event.data.type, event.data.message);
    }
});

function addAlert(type, message) {
    const alerts = document.getElementById('alerts');
    const div = document.createElement('div');
    div.className = 'alert ' + type;
    div.innerText = message;
    alerts.prepend(div);
}

function closeDashboard() {
    document.getElementById('dashboard').style.display = 'none';
    fetch('https://pt-admin-dashboard/close', { method: 'POST' });
}
