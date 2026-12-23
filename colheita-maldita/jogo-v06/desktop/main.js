const { app, BrowserWindow, Menu } = require('electron');
const path = require('path');

let win = null;
const gotLock = app.requestSingleInstanceLock();
if (!gotLock) {
  app.quit();
} else {
  app.on('second-instance', () => {
    if (win) { if (win.isMinimized()) win.restore(); win.focus(); }
  });

  function createWindow() {
    win = new BrowserWindow({
      width: 1280,
      height: 720,
      minWidth: 854,
      minHeight: 480,
      backgroundColor: '#10150f',
      title: 'Colheita Maldita — v0.5 O Sobrevivente',
      autoHideMenuBar: true,
      show: false,
      webPreferences: {
        nodeIntegration: false,
        contextIsolation: true,
        sandbox: true
      }
    });
    Menu.setApplicationMenu(null);
    win.loadFile(path.join(__dirname, 'game', 'index.html'));
    win.once('ready-to-show', () => win.show());
    // F11 / Alt+Enter alterna tela cheia; Esc sai da tela cheia
    win.webContents.on('before-input-event', (event, input) => {
      if (input.type !== 'keyDown') return;
      if (input.key === 'F11' || (input.alt && input.key === 'Enter')) {
        win.setFullScreen(!win.isFullScreen());
        event.preventDefault();
      } else if (input.key === 'Escape' && win.isFullScreen()) {
        win.setFullScreen(false);
      }
    });
    win.webContents.setWindowOpenHandler(() => ({ action: 'deny' }));
    win.on('closed', () => { win = null; });
  }

  app.whenReady().then(createWindow);
  app.on('window-all-closed', () => app.quit());
  app.on('activate', () => { if (BrowserWindow.getAllWindows().length === 0) createWindow(); });
}
