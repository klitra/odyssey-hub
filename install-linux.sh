#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGIN_ID="com.klitra.odysseyhub"

echo "==> Instalando monitor-ctl em ~/.local/bin/monitor-ctl..."
mkdir -p "$HOME/.local/bin" "$HOME/.local/share/applications" "$HOME/.local/share/kglobalaccel"
cp "$REPO_DIR/bin/monitor-ctl" "$HOME/.local/bin/monitor-ctl"
chmod +x "$HOME/.local/bin/monitor-ctl"

# Atualiza wrapper de atalho global Super+Alt+D -> HDMI (0x06)
cat > "$HOME/.local/bin/monitor-switch-hdmi" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail
exec "$HOME/.local/bin/monitor-ctl" input hdmi
EOF
chmod +x "$HOME/.local/bin/monitor-switch-hdmi"

if command -v kpackagetool6 >/dev/null 2>&1; then
  if kpackagetool6 --type Plasma/Applet --show "$PLUGIN_ID" >/dev/null 2>&1; then
    echo "==> Atualizando widget Plasma 6 ($PLUGIN_ID)..."
    kpackagetool6 --type Plasma/Applet --upgrade "$REPO_DIR/plasma-applet"
  else
    echo "==> Instalando widget Plasma 6 ($PLUGIN_ID)..."
    kpackagetool6 --type Plasma/Applet --install "$REPO_DIR/plasma-applet"
  fi
fi

# Instala serviço unificado de usuário (USB Switch + Bluetooth Auto-Switch, 0% CPU idle)
if [ -f "$REPO_DIR/systemd/odyssey-hub-watch.service" ] && command -v systemctl >/dev/null 2>&1; then
  echo "==> Instalando serviço systemd --user (odyssey-hub-watch.service)..."
  mkdir -p "$HOME/.config/systemd/user"
  if systemctl --user is-enabled odyssey-usb-watch.service >/dev/null 2>&1 || [ -f "$HOME/.config/systemd/user/odyssey-usb-watch.service" ]; then
    systemctl --user disable --now odyssey-usb-watch.service >/dev/null 2>&1 || true
    rm -f "$HOME/.config/systemd/user/odyssey-usb-watch.service"
  fi
  cp "$REPO_DIR/systemd/odyssey-hub-watch.service" "$HOME/.config/systemd/user/odyssey-hub-watch.service"
  systemctl --user daemon-reload
  systemctl --user enable odyssey-hub-watch.service
  systemctl --user restart odyssey-hub-watch.service
fi

"$HOME/.local/bin/monitor-ctl" status || true
echo "==> Instalação Linux concluída!"
