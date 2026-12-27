# Odyssey Monitor Hub (`monitor-ctl`)

Central unificada de controle **DDC/CI** para monitores **Samsung Odyssey G5 (`LC34G55T`)** — e qualquer monitor compatível com DDC/CI — funcionando de forma idêntica no **Linux / KDE Plasma 6** (`ddcutil`) e no **macOS Apple Silicon** (`m1ddc`).

A minimalist **macOS Graphite** monitor control hub (CLI + KDE Plasma 6 top-bar widget + macOS SwiftBar menu bar plugin) to switch inputs (`PC DisplayPort ↔ Mac HDMI`), adjust brightness/contrast/sharpness/RGB tone, apply presets, and reverse-engineer proprietary VCP codes.

---

## Códigos VCP validados no Samsung Odyssey G5 (`LC34G55T`)

| Recurso | VCP | Valores confirmados |
|---|---|---|
| **Entrada DisplayPort (PC)** | `0x60` | **`0x09`** (decimal `9`) |
| **Entrada HDMI (Mac M1)** | `0x60` | **`0x06`** (decimal `6`) |
| **Brilho** | `0x10` | `0–100` |
| **Contraste** | `0x12` | `0–100` |
| **Nitidez (Sharpness)** | `0x87` | `0–25` (mapeado para `0–100%` em passos de 4%) |
| **Ganho RGB (R / G / B)** | `0x16` / `0x18` / `0x1A` | `0–100` (tons *Quente*, *Neutro* e *Frio*) |
| **Desligar Painel** | `0xD6` | `0x05` |

---

## Instalação no Linux (KDE Plasma 6)

```bash
git clone https://github.com/klitra/odyssey-hub.git
cd odyssey-hub
chmod +x install-linux.sh bin/monitor-ctl
./install-linux.sh
```

- Instala o CLI universal `monitor-ctl` em `~/.local/bin/monitor-ctl`.
- Instala o widget nativo **Odyssey Monitor Hub** (`com.klitra.odysseyhub`) no estilo **macOS Grafite** para a barra superior do Plasma 6 (troca PC/Mac, toggles **Auto-Switch USB** e **Auto-Switch Bluetooth**, sliders de Brilho/Contraste/Nitidez, Tom de Cor RGB, 4 Perfis Rápidos e Desligar Painel).
- Instala o serviço unificado `odyssey-hub-watch.service` (sem `sudo`, 0% CPU em repouso) para trocar a entrada do monitor automaticamente via **Switch USB** e/ou **Bluetooth** (`BT1 ↔ BT2`).
- Dica de atalho global com uma mão (mesmas teclas físicas no Linux e Mac): **`Super + Alt + D`** → `monitor-ctl input hdmi`.

### Auto-Switch via Switch USB e Bluetooth (`BT1 ↔ BT2`, 100% offline / imune a VPN)

O daemon unificado (`monitor-ctl watch`) funciona no **Linux** (via `udevadm` + `BlueZ`) e no **macOS** (via `ioreg` + `LaunchAgent`) sem rede local e sem permissões invasivas:

- **Switch USB (Linux):** detecta quando um dispositivo do seu Switch USB (ex.: mesa de áudio ou webcam) entra ou sai do PC e troca o monitor nos dois sentidos (`DP ↔ HDMI`).
- **Bluetooth *pull-on-connect* (Linux `BT1` + macOS `BT2`):**
  - No Linux, quando o teclado conecta no canal **`BT1`**, o PC puxa o monitor para **DisplayPort (`0x09`)**.
  - No Mac, quando o teclado conecta no canal **`BT2`**, o Mac puxa o monitor para **HDMI (`0x06`)**.
  - Como ambos operam por padrão em modo *pull-on-connect*, mudar o teclado para **`2.4GHz`** (jogos no PC) ou entrar em *sleep* de bateria **nunca** causa trocas acidentais, e há *cooldown* compartilhado com o Switch USB para evitar piscada dupla.

```bash
# Switch USB (Linux)
monitor-ctl auto-switch list-usb                      # Lista os dispositivos USB conectados (VID:PID)
monitor-ctl auto-switch set <VID:PID> "Nome"          # Vincula o dispositivo do Switch USB e ativa
monitor-ctl auto-switch toggle                        # Pausa/reativa (ou use o toggle no widget)

# Bluetooth BT1 (Linux) / BT2 (macOS)
monitor-ctl auto-bt list                              # Lista dispositivos Bluetooth pareados/conectados
monitor-ctl auto-bt set "<MAC ou Nome>"               # Vincula o teclado/mouse e ativa pull-on-connect
monitor-ctl auto-bt toggle                            # Pausa/reativa (ideal para tela dividida / PBP)
```

---

## Instalação no macOS (Apple Silicon M1/M2/M3/M4)

```bash
git clone https://github.com/klitra/odyssey-hub.git
cd odyssey-hub
chmod +x macos/install-mac.sh macos/odyssey-hub.1m.sh bin/monitor-ctl
./macos/install-mac.sh
```

- Instala `m1ddc` via Homebrew e o mesmo CLI `monitor-ctl`.
- Para voltar do **Mac → PC (DisplayPort `0x09`)** com as **mesmas teclas físicas** (`Super + Alt + D` → `⌃⌥D` no Mac): crie um atalho no app *Atalhos (Shortcuts)* executando `~/.local/bin/monitor-ctl input dp`.
- Opcional: instale o **SwiftBar** (`brew install --cask swiftbar`) e copie `macos/odyssey-hub.1m.sh` para ter o menu na barra superior do macOS.

---

## Comandos do `monitor-ctl`

```bash
monitor-ctl status [--json]            # Lê entrada, brilho, contraste, nitidez e RGB
monitor-ctl input hdmi                 # Troca para Mac (HDMI 0x06)
monitor-ctl input dp                   # Troca para PC (DisplayPort 0x09)
monitor-ctl brightness 50              # Define brilho (ou +10 / -10)
monitor-ctl contrast 65                # Define contraste (ou +5 / -5)
monitor-ctl sharpness 60               # Define nitidez (0-100%, passos de 4%)
monitor-ctl tone quente|neutro|frio    # Altera ganho RGB (Quente/Neutro/Frio)
monitor-ctl rgb 50 43 34               # Ganho RGB manual
monitor-ctl preset dia|noite|jogo|filme
monitor-ctl auto-switch [status|on|off|toggle|list-usb|set <VID:PID> [Nome]]
monitor-ctl auto-bt [status|list|set <MAC|Nome>|on|off|toggle|on-disconnect <hdmi|dp|none>]
monitor-ctl watch                      # Daemon unificado USB Switch + Bluetooth
monitor-ctl off                        # Desliga só o painel
monitor-ctl vcp <HEX> [VALOR]          # Lê/grava qualquer código VCP
monitor-ctl diff                       # Assistente interativo para mapear códigos secretos do OSD!
```

Todos os perfis, tons e códigos de entrada podem ser personalizados em `~/.config/odyssey-hub/config.json`.

## License

MIT
