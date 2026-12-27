#!/usr/bin/env bash
# <xbar.title>Odyssey Monitor Hub</xbar.title>
# <xbar.version>v1.3</xbar.version>
# <xbar.author>klitra</xbar.author>
# <xbar.desc>Control Samsung Odyssey G5 (Input DP/HDMI, Auto-Switch BT, Brightness, Contrast, RGB Tone, Presets) via m1ddc</xbar.desc>
# <swiftbar.hideAbout>true</swiftbar.hideAbout>
# <swiftbar.hideRunInTerminal>true</swiftbar.hideRunInTerminal>
# <swiftbar.hideLastUpdated>true</swiftbar.hideLastUpdated>

export PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"
CTL="$HOME/.local/bin/monitor-ctl"

BT_LINE=""
if [ -x "$CTL" ]; then
  BT_LINE=$("$CTL" auto-bt status --json 2>/dev/null | python3 -c '
import json, sys
try:
    d = json.load(sys.stdin)
    name = d.get("auto_bt_device_name") or d.get("auto_bt_device_id") or ""
    if name:
        on = d.get("auto_bt_enabled", False)
        conn = d.get("auto_bt_connected", False)
        icon = "●" if conn else "○"
        st = "Ligado" if on else "Pausado"
        print(f"{icon} Auto-Switch BT ({name}): {st}")
except Exception:
    pass
' 2>/dev/null || true)
fi

echo "🖥️ | sfimage=display"
echo "---"
echo "Odyssey G5 Control"
echo "---"
echo "Trocar para PC (DisplayPort) | bash='$CTL' param1=input param2=dp terminal=false"
echo "Puxar para Mac (HDMI) | bash='$CTL' param1=input param2=hdmi terminal=false"
if [ -n "$BT_LINE" ]; then
  echo "$BT_LINE | bash='$CTL' param1=auto-bt param2=toggle terminal=false refresh=true"
fi
echo "---"
echo "Perfis"
echo "-- Dia (75% • Neutro) | bash='$CTL' param1=preset param2=dia terminal=false refresh=true"
echo "-- Noite (20% • Quente) | bash='$CTL' param1=preset param2=noite terminal=false refresh=true"
echo "-- Jogo (85% • Vivo) | bash='$CTL' param1=preset param2=jogo terminal=false refresh=true"
echo "-- Filme (60% • Contraste) | bash='$CTL' param1=preset param2=filme terminal=false refresh=true"
echo "---"
echo "Tom de Cor (RGB)"
echo "-- Quente (4000K) | bash='$CTL' param1=tone param2=quente terminal=false"
echo "-- Neutro (6500K) | bash='$CTL' param1=tone param2=neutro terminal=false"
echo "-- Frio (9300K) | bash='$CTL' param1=tone param2=frio terminal=false"
echo "---"
echo "Brilho"
echo "-- 100% | bash='$CTL' param1=brightness param2=100 terminal=false"
echo "-- 75% | bash='$CTL' param1=brightness param2=75 terminal=false"
echo "-- 50% | bash='$CTL' param1=brightness param2=50 terminal=false"
echo "-- 20% | bash='$CTL' param1=brightness param2=20 terminal=false"
echo "---"
echo "Desligar Painel | bash='$CTL' param1=off terminal=false"
