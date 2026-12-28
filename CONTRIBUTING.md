# Como Contribuir — odyssey-hub

Obrigado por contribuir com o `odyssey-hub`!

## Fluxo de trabalho

1. Crie uma branch a partir da `main` usando prefixo semântico (`feat/...`, `fix/...`, `docs/...`, `refactor/...`, `test/...`).
2. Faça commits claros seguindo **Conventional Commits** (`feat:`, `fix:`, `docs:`, `test:`, `chore:`).
3. Abra um Pull Request descrevendo o objetivo, o impacto e os testes executados.

## Validação local antes do PR

```bash
python3 -m py_compile bin/monitor-ctl
bash -n install-linux.sh macos/install-mac.sh macos/odyssey-hub.1m.sh
python3 -m json.tool plasma-applet/metadata.json > /dev/null
pytest tests/test_monitor_ctl.py -q
```

Se houver `ruff` disponível:

```bash
ruff check tests/test_monitor_ctl.py
```

## Segurança e privacidade

- Nunca comite números de série reais, endereços MAC reais, tokens, credenciais ou dados pessoais (PII).
- Não altere códigos VCP padrão sem documentar a fonte/teste no hardware.
