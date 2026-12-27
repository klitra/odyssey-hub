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

"$HOME/.local/bin/monitor-ctl" status || true
echo "==> Instalação Linux concluída!"
