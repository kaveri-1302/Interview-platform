// Auto-dismiss alerts after 4 seconds
document.addEventListener('DOMContentLoaded', () => {
    const alerts = document.querySelectorAll('.alert');
    alerts.forEach(alert => {
        setTimeout(() => {
            alert.style.transition = 'opacity 0.5s ease';
            alert.style.opacity = '0';
            setTimeout(() => alert.remove(), 500);
        }, 4000);
    });
});

// Word counter for interview answer textareas
document.addEventListener('DOMContentLoaded', () => {
    const textareas = document.querySelectorAll('.question-card textarea');
    textareas.forEach(ta => {
        const counter = document.createElement('div');
        counter.style.fontSize = '0.8rem';
        counter.style.color = '#9ca3af';
        counter.style.marginTop = '0.3rem';
        counter.textContent = '0 words';
        ta.parentNode.appendChild(counter);

        ta.addEventListener('input', () => {
            const words = ta.value.trim().split(/\s+/).filter(Boolean).length;
            counter.textContent = `${words} words`;
        });
    });
});
