// Security Engine: Inactivity Timeout & Heartbeat
let idleTime = 0;
const idleLimit = 5; // Minutes

function timerIncrement() {
    idleTime++;
    if (idleTime >= idleLimit) {
        window.location.href = 'Logout.aspx';
    }
}

// Reset timer on user interaction
document.addEventListener('mousemove', () => idleTime = 0);
document.addEventListener('keypress', () => idleTime = 0);
setInterval(timerIncrement, 60000); // Check every minute

// Heartbeat: Prevent session expiration during active work
setInterval(() => {
    fetch('Heartbeat.aspx');
}, 240000); // Every 4 mins