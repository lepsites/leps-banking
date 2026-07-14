const wrapper = document.getElementById('bank-wrapper');
const bankTitle = document.getElementById('bank-title');
const userName = document.getElementById('user-name');
const bankBalance = document.getElementById('bank-balance');
const cashBalance = document.getElementById('cash-balance');
const transferSection = document.getElementById('transfer-section');

window.addEventListener('message', function(event) {
    let data = event.data;

    if (data.action === "openBank") {
        wrapper.style.display = 'flex'; 
        userName.innerText = data.name;
        bankBalance.innerText = data.bank.toLocaleString('en-US');
        cashBalance.innerText = data.cash.toLocaleString('en-US');

        if (data.isATM) {
            bankTitle.innerText = "ATM CİHAZI";
            transferSection.style.display = 'none';
        } else {
            bankTitle.innerText = "FLEECA BANK";
            transferSection.style.display = 'flex';
        }
    } 
    else if (data.action === "updateBalances") {
        bankBalance.innerText = data.bank.toLocaleString('en-US');
        cashBalance.innerText = data.cash.toLocaleString('en-US');
    }
});

function doAction(type) {
    let amount = 0;
    let targetId = null;

    if (type === 'withdraw' || type === 'deposit') {
        amount = document.getElementById('amount-input').value;
        if (!amount || amount <= 0) return;
        document.getElementById('amount-input').value = '';
    } 
    else if (type === 'transfer') {
        amount = document.getElementById('transfer-amount').value;
        targetId = document.getElementById('transfer-id').value;
        if (!amount || amount <= 0 || !targetId) return;
        document.getElementById('transfer-amount').value = '';
        document.getElementById('transfer-id').value = '';
    }

    fetch(`https://${GetParentResourceName()}/action`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
            type: type,
            amount: amount,
            targetId: targetId
        })
    });
}

document.addEventListener('keydown', function(event) {
    if (event.key === "Escape") {
        wrapper.style.display = 'none';
        fetch(`https://${GetParentResourceName()}/close`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({})
        });
    }
});