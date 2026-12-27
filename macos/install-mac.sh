#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "==> Instalando m1ddc via Homebrew (macOS Apple Silicon)..."
if ! command -v brew >/dev/null 2>&1; then
  echo "Erro: Homebrew não encontrado. Instale em https://brew.sh" >&2
  exit 1
fi

brew list m1ddc >/dev/null 2>&1 || brew install m1ddc

echo "==> Instalando monitor-ctl em ~/.local/bin/monitor-ctl..."
mkdir -p "$HOME/.local/bin"
cp "$REPO_DIR/bin/monitor-ctl" "$HOME/.local/bin/monitor-ctl"
chmod +x "$HOME/.local/bin/monitor-ctl"

# Inicializa ~/.config/odyssey-hub/config.json com os códigos reais do Odyssey G5 (DP=0x09, HDMI=0x06)
"$HOME/.local/bin/monitor-ctl" --help >/dev/null

echo ""
echo "Pronto no Mac!"
echo "Comandos disponíveis (adicione ~/.local/bin ao PATH se necessário):"
echo "  monitor-ctl input dp        # Volta o Odyssey G5 para o PC Fedora (DisplayPort 0x09)"
echo "  monitor-ctl preset dia      # Brilho 75% / 6500K"
echo "  monitor-ctl preset noite    # Brilho 20% / quente"
echo "  monitor-ctl brightness 50   # Ajusta brilho"
echo ""
echo "Dica para barra de menus no Mac:"
echo "  Instale o SwiftBar (brew install --cask swiftbar) e copie macos/odyssey-hub.1m.sh para a pasta de plugins do SwiftBar!"
echo "Dica para usar as MESMAS teclas físicas do Fedora (Super+Alt+D -> Control+Option+D no Mac):"
echo "  No app Atalhos (Shortcuts) -> Novo Atalho -> 'Executar Script de Shell': ~/.local/bin/monitor-ctl input dp"
echo "  Em Detalhes do Atalho -> Adicionar Atalho de Teclado -> aperte Super+Alt+D (aparecerá ⌃⌥D)"
