#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PLIST_LABEL="com.klitra.odysseyhub.watch"
PLIST_DST="$HOME/Library/LaunchAgents/${PLIST_LABEL}.plist"

echo "==> Instalando m1ddc via Homebrew (macOS Apple Silicon)..."
if ! command -v brew >/dev/null 2>&1; then
  echo "Erro: Homebrew não encontrado. Instale em https://brew.sh" >&2
  exit 1
fi

brew list m1ddc >/dev/null 2>&1 || brew install m1ddc

echo "==> Instalando monitor-ctl em ~/.local/bin/monitor-ctl..."
mkdir -p "$HOME/.local/bin" "$HOME/Library/LaunchAgents" "$HOME/Library/Logs"
cp "$REPO_DIR/bin/monitor-ctl" "$HOME/.local/bin/monitor-ctl"
chmod +x "$HOME/.local/bin/monitor-ctl"

# Inicializa ~/.config/odyssey-hub/config.json com os códigos reais do Odyssey G5 (DP=0x09, HDMI=0x06)
"$HOME/.local/bin/monitor-ctl" --help >/dev/null

# Instala LaunchAgent para Auto-Switch Bluetooth (puxa HDMI quando BT2 conecta, sem root/VPN)
if [ -f "$REPO_DIR/macos/${PLIST_LABEL}.plist" ]; then
  echo "==> Instalando LaunchAgent (${PLIST_LABEL})..."
  sed "s|__HOME__|$HOME|g" "$REPO_DIR/macos/${PLIST_LABEL}.plist" > "$PLIST_DST"
  launchctl bootout "gui/$(id -u)" "$PLIST_DST" >/dev/null 2>&1 || launchctl unload "$PLIST_DST" >/dev/null 2>&1 || true
  launchctl bootstrap "gui/$(id -u)" "$PLIST_DST" >/dev/null 2>&1 || launchctl load -w "$PLIST_DST"
fi

echo ""
echo "==> Dispositivos Bluetooth HID conectados agora neste Mac:"
"$HOME/.local/bin/monitor-ctl" auto-bt list || true

echo ""
echo "============================================================"
echo "  Pronto no Mac! Próximos passos rápidos:"
echo "============================================================"
echo "1) Ative o Auto-Switch Bluetooth (ex.: teclado BT2 puxando a tela pro Mac):"
echo "     ~/.local/bin/monitor-ctl auto-bt set \"<Nome ou MAC do Teclado>\""
echo ""
echo "2) (Opcional) Evite piscada dupla se você também usa um Switch USB no Linux:"
echo "     ~/.local/bin/monitor-ctl auto-switch set <VID:PID> \"<Nome do USB>\""
echo "     ~/.local/bin/monitor-ctl auto-switch off"
echo ""
echo "3) Comandos úteis:"
echo "     monitor-ctl input dp        # Volta o Odyssey G5 para o PC (DisplayPort 0x09)"
echo "     monitor-ctl input hdmi      # Puxa o Odyssey G5 para o Mac (HDMI 0x06)"
echo "     monitor-ctl auto-bt toggle  # Pausa/reativa Auto-Switch BT (para tela dividida)"
echo "     tail -f ~/Library/Logs/odyssey-hub-watch.log"
echo ""
echo "4) Menu na barra superior (SwiftBar):"
echo "     brew install --cask swiftbar  # e copie macos/odyssey-hub.1m.sh para a pasta de plugins"
echo "5) Atalho físico igual ao Fedora (Super+Alt+D -> ⌃⌥D):"
echo "     App Atalhos (Shortcuts) -> 'Executar Script de Shell': ~/.local/bin/monitor-ctl input dp"
