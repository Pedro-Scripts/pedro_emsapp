window.addEventListener('message', function(event) {
    if (event.data.action === 'open') {
        document.getElementById('app').classList.remove('hidden');
    }
});

document.getElementById('emsForm').addEventListener('submit', function(e) {
    e.preventDefault();

    const data = {
        name: document.getElementById('name').value,
        phone: document.getElementById('phone').value,
        experience: document.getElementById('experience').value,
        reason: document.getElementById('reason').value,
        hire: document.getElementById('hire').value
    };

    fetch(`https://${GetParentResourceName()}/submitApplication`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(data)
    }).then(resp => resp.json())
      .then(() => {
          document.getElementById('app').classList.add('hidden');
          document.getElementById('emsForm').reset();
      });
});

document.getElementById('closeBtn').addEventListener('click', function() {
    fetch(`https://${GetParentResourceName()}/close`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' }
    }).then(() => {
        document.getElementById('app').classList.add('hidden');
    });
});
