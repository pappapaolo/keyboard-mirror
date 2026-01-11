const { app, BrowserWindow, ipcMain } = require('electron');
const path = require('path');
let uIOhook;

try {
  uIOhook = require('uiohook-napi').uIOhook;
} catch (e) {
  console.warn('uiohook-napi not found, global keystrokes will not work until dependencies are installed.');
}

let win = null;

function createWindow() {
  win = new BrowserWindow({
    width: 850,
    height: 300,
    frame: false,
    transparent: true,
    backgroundColor: '#00000000', // Fully transparent hex
    alwaysOnTop: true,
    hasShadow: true,
    focusable: false,
    vibrancy: 'hud', // Standard dark liquid glass
    // Options: 'hud', 'popover', 'sidebar', 'header', 'sheet', 'window', 'under-window', 'tooltip', 'content', 'selection', 'material', 'ultra-dark', 'titlebar', 'menu', 'popover', 'sidebar', 'header', 'sheet', 'window', 'hud', 'fullscreen-ui', 'tooltip', 'content', 'under-window', 'under-page', 'vibrant'
    // 'hud' is classic dark glass. 'under-window' matches the desktop.
    // 'cheerless' is an undocumented high-contrast dark glass used by some internal apps.
    // Let's stick to 'hud' as requested for "liquid glass" usually.
    visualEffectState: 'active',
    icon: path.join(__dirname, 'icon.png'),
    roundedCorners: true,
    webPreferences: {
      nodeIntegration: true,
      contextIsolation: false
    }
  });

  // Enforce aspect ratio
  win.setAspectRatio(850 / 300);

  win.loadFile('index.html');

  if (uIOhook) {
    uIOhook.on('keydown', (e) => win.webContents.send('keydown', e));
    uIOhook.on('keyup', (e) => win.webContents.send('keyup', e));
    uIOhook.start();
  }
}

// Single Instance Lock for "Instant" Toggling
const gotTheLock = app.requestSingleInstanceLock();

if (!gotTheLock) {
  app.quit();
} else {
  app.on('second-instance', () => {
    // Someone tried to run a second instance, we should toggle visibility
    if (win) {
      if (win.isVisible()) {
        win.hide();
      } else {
        win.show();
      }
    }
  });

  app.whenReady().then(() => {
    app.dock.hide();
    createWindow();
  });
}

app.on('window-all-closed', () => {
  if (uIOhook) uIOhook.stop();
  if (process.platform !== 'darwin') app.quit();
});
