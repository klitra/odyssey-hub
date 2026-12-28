# AGENTS.md — odyssey-hub

Guia rápido para agentes de IA que trabalham neste repositório.

## Visão geral

Controlador DDC/CI multiplataforma para monitor Samsung Odyssey G5 (Linux via `ddcutil` + applet KDE Plasma 6 + macOS Apple Silicon via `m1ddc`).

## Estrutura principal

- `bin/monitor-ctl` — CLI Python principal (sem extensão `.py`, executável via `python3` / shebang).
- `plasma-applet/contents/ui/main.qml` — Interface do applet KDE Plasma 6.
- `plasma-applet/metadata.json` — Metadados do plasmoid (`com.klitra.odysseyhub`, Plasma 6.0+).
- `macos/install-mac.sh` — Instalador macOS (`m1ddc` + LaunchAgent).
- `macos/odyssey-hub.1m.sh` — Plugin de barra de menu para macOS.
- `macos/com.klitra.odysseyhub.watch.plist` — Definição do LaunchAgent de monitoramento.
- `systemd/odyssey-hub-watch.service` — Serviço systemd de usuário para monitoramento no Linux.
- `install-linux.sh` — Instalador Linux.
- `tests/test_monitor_ctl.py` — Testes unitários offline/mockados para `bin/monitor-ctl`.

## Códigos VCP de referência (SSOT em `bin/monitor-ctl`)

- `0x60` — Entrada de vídeo (`dp` = `0x09`, `hdmi` = `0x06`).
- `0x10` — Brilho (0–100).
- `0x12` — Contraste (0–100).
- `0x87` — Nitidez (raw 0–25 mapeado para 0–100% com passo 4).
- `0x16` / `0x18` / `0x1A` — Canais RGB.
- `0xD6` — Energia (`0x05` = desligar / standby).

## Validação obrigatória

```bash
python3 -m py_compile bin/monitor-ctl
bash -n install-linux.sh macos/install-mac.sh macos/odyssey-hub.1m.sh
python3 -m json.tool plasma-applet/metadata.json > /dev/null
pytest tests/test_monitor_ctl.py -q
```

## Regras

- Manter compatibilidade entre Linux (`ddcutil`) e macOS (`m1ddc`) sem efeitos colaterais no import de `bin/monitor-ctl`.
- Usar Conventional Commits (`feat:`, `fix:`, `docs:`, `test:`, `chore:`).
- Nunca incluir números de série reais, endereços MAC reais, tokens ou dados pessoais (PII).
- Nunca criar ou enviar tags git sem pedido explícito do mantenedor.
