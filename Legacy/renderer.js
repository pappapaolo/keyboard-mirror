const { ipcRenderer } = require('electron');

const keys = document.querySelectorAll('.key');
const keyMap = {};

// Map data-key to element
keys.forEach(k => {
    const code = k.getAttribute('data-key');
    if (code) keyMap[code] = k;
});

ipcRenderer.on('keydown', (event, { keycode }) => {
    const keyElement = keyMap[keycode];
    if (keyElement) {
        keyElement.classList.add('active');
    }
});

ipcRenderer.on('keyup', (event, { keycode }) => {
    const keyElement = keyMap[keycode];
    if (keyElement) {
        keyElement.classList.remove('active');
    }
});

// Auto-Scaling Logic
function scaleContent() {
    const keyboard = document.getElementById('keyboard');
    // Base size we designed for (approx width of keys + gaps)
    // 14 keys * 45px approx = 630px min width? Let's assume base is 800x300 container
    const baseWidth = 830;
    const baseHeight = 280;

    const availableWidth = window.innerWidth;
    const availableHeight = window.innerHeight;

    const scaleX = availableWidth / baseWidth;
    const scaleY = availableHeight / baseHeight;

    // Maintain aspect ratio, fit within window
    const scale = Math.min(scaleX, scaleY) * 0.95; // 0.95 for padding

    keyboard.style.transform = `scale(${scale})`;
}

window.addEventListener('resize', scaleContent);
scaleContent(); // Initial scale
