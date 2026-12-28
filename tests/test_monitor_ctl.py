"""Offline unit tests for odyssey-hub bin/monitor-ctl."""

from __future__ import annotations

import importlib.machinery
import importlib.util
import json
import sys
from pathlib import Path
from types import ModuleType

import pytest

MONITOR_CTL_PATH = Path(__file__).resolve().parent.parent / "bin" / "monitor-ctl"


def _load_monitor_ctl() -> ModuleType:
    loader = importlib.machinery.SourceFileLoader("monitor_ctl", str(MONITOR_CTL_PATH))
    spec = importlib.util.spec_from_loader(loader.name, loader)
    assert spec is not None
    module = importlib.util.module_from_spec(spec)
    loader.exec_module(module)
    return module


@pytest.fixture(scope="module")
def ctl() -> ModuleType:
    return _load_monitor_ctl()


def test_default_config_and_scan_codes(ctl: ModuleType) -> None:
    cfg = ctl.DEFAULT_CONFIG
    assert cfg["inputs"]["dp"] == "0x09"
    assert cfg["inputs"]["hdmi"] == "0x06"
    assert set(cfg["tones"].keys()) == {"quente", "neutro", "frio"}
    assert set(cfg["presets"].keys()) == {"dia", "noite", "jogo", "filme"}
    for code in ("10", "12", "16", "18", "1A", "60", "87"):
        assert code in ctl.SCAN_CODES


@pytest.mark.parametrize(
    ("raw", "expected"),
    [
        (9, 9),
        ("0x09", 9),
        (" 0x1A ", 26),
        ("42", 42),
    ],
)
def test_parse_hex_int(ctl: ModuleType, raw: int | str, expected: int) -> None:
    assert ctl.parse_hex_int(raw) == expected


@pytest.mark.parametrize(
    ("val", "lo", "hi", "expected"),
    [
        (50, 0, 100, 50),
        (-5, 0, 100, 0),
        (150, 0, 100, 100),
        (30, 0, 25, 25),
    ],
)
def test_clamp(ctl: ModuleType, val: int, lo: int, hi: int, expected: int) -> None:
    assert ctl.clamp(val, lo, hi) == expected


def test_norm_bt_id_and_is_mac_address(ctl: ModuleType) -> None:
    assert ctl.norm_bt_id("AA:BB:CC:DD:EE:FF") == "aabbccddeeff"
    assert ctl.norm_bt_id("aa-bb-cc-11-22-33") == "aabbcc112233"
    assert ctl.norm_bt_id("") == ""
    assert ctl.is_mac_address("AA:BB:CC:DD:EE:FF") is True
    assert ctl.is_mac_address("aa-bb-cc-11-22-33") is True
    assert ctl.is_mac_address("not-a-mac") is False
    assert ctl.is_mac_address("") is False


@pytest.mark.parametrize(
    ("raw", "default_target", "expected"),
    [
        ("auto", "hdmi", "hdmi"),
        ("AUTO", "dp", "dp"),
        ("none", "hdmi", ""),
        ("off", "dp", ""),
        ("", "hdmi", ""),
        ("hdmi", "dp", "hdmi"),
    ],
)
def test_resolve_bt_target(
    ctl: ModuleType, raw: str, default_target: str, expected: str
) -> None:
    assert ctl.resolve_bt_target(raw, default_target) == expected


@pytest.mark.parametrize(
    ("raw", "current", "expected"),
    [
        ("75", 20, 75),
        ("+10", 50, 60),
        ("-30", 10, 0),
        ("+80", 50, 100),
        ("+5", None, 55),
    ],
)
def test_resolve_relative(
    ctl: ModuleType, raw: str, current: int | None, expected: int
) -> None:
    assert ctl.resolve_relative(raw, current) == expected


def test_detect_tone_name(ctl: ModuleType) -> None:
    cfg = ctl.DEFAULT_CONFIG
    assert ctl.detect_tone_name(cfg, [50, 50, 50]) == "neutro"
    assert ctl.detect_tone_name(cfg, [49, 44, 35]) == "quente"
    assert ctl.detect_tone_name(cfg, [10, 20, 90]) == "custom"
    assert ctl.detect_tone_name(cfg, [50, 50]) == "custom"
    assert ctl.detect_tone_name(cfg, []) == "custom"
    assert ctl.detect_tone_name(cfg, [50, None, 50]) == "custom"
    assert ctl.detect_tone_name({"tones": {"quente": {"rgb": [50, 50]}}}, [50, 50, 50]) == "custom"


def test_invalid_numeric_cli_inputs(
    ctl: ModuleType, monkeypatch: pytest.MonkeyPatch, capsys: pytest.CaptureFixture[str]
) -> None:
    monkeypatch.setattr(ctl, "is_macos", lambda: False)
    monkeypatch.setattr(
        ctl, "linux_get_status", lambda _cfg: {"brightness": 50, "contrast": 50}
    )
    cfg = ctl.DEFAULT_CONFIG

    assert ctl.cmd_brightness(cfg, "abc") is False
    assert "Invalid numeric value" in capsys.readouterr().err

    assert ctl.cmd_contrast(cfg, "+abc") is False
    assert "Invalid numeric value" in capsys.readouterr().err

    assert ctl.cmd_sharpness(cfg, "abc") is False
    assert "Invalid numeric value" in capsys.readouterr().err

    assert ctl.cmd_rgb(cfg, "50", "bad", "50") is False
    assert "Invalid numeric value" in capsys.readouterr().err


def test_config_ensure_save_and_load(
    ctl: ModuleType, tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    cfg_dir = tmp_path / "odyssey-hub"
    cfg_file = cfg_dir / "config.json"
    monkeypatch.setattr(ctl, "CONFIG_DIR", cfg_dir)
    monkeypatch.setattr(ctl, "CONFIG_FILE", cfg_file)

    ctl.ensure_config()
    assert cfg_file.is_file()
    loaded = ctl.load_config()
    assert loaded["inputs"]["dp"] == "0x09"

    loaded["inputs"]["dp"] = "0x0f"
    ctl.save_config(loaded)
    assert not cfg_file.with_suffix(".json.tmp").exists()
    assert json.loads(cfg_file.read_text(encoding="utf-8"))["inputs"]["dp"] == "0x0f"

    cfg_file.write_text("{invalid json", encoding="utf-8")
    assert ctl.load_config()["inputs"]["dp"] == "0x09"


def test_cmd_input_toggle_and_validation(
    ctl: ModuleType, monkeypatch: pytest.MonkeyPatch, capsys: pytest.CaptureFixture[str]
) -> None:
    monkeypatch.setattr(ctl, "is_macos", lambda: False)
    calls: list[tuple[str, str]] = []
    monkeypatch.setattr(
        ctl, "linux_get_status", lambda _cfg: {"input": "dp", "input_hex": "0x09"}
    )
    monkeypatch.setattr(
        ctl,
        "linux_set_vcp",
        lambda _cfg, code, val, noverify=False: (calls.append((code, val)) or True),
    )

    assert ctl.cmd_input(ctl.DEFAULT_CONFIG, "toggle") is True
    assert calls == [("60", "0x06")]
    assert "input=hdmi (0x06)" in capsys.readouterr().out

    assert ctl.cmd_input(ctl.DEFAULT_CONFIG, "invalid_port") is False
    assert "Unknown input" in capsys.readouterr().err


def test_main_help_does_not_touch_hardware(
    ctl: ModuleType,
    tmp_path: Path,
    monkeypatch: pytest.MonkeyPatch,
    capsys: pytest.CaptureFixture[str],
) -> None:
    cfg_dir = tmp_path / "odyssey-hub"
    monkeypatch.setattr(ctl, "CONFIG_DIR", cfg_dir)
    monkeypatch.setattr(ctl, "CONFIG_FILE", cfg_dir / "config.json")
    monkeypatch.setattr(sys, "argv", ["monitor-ctl", "--help"])

    ctl.main()
    out = capsys.readouterr().out
    assert "monitor-ctl" in out
    assert "auto-switch" in out
    assert "auto-bt" in out


def test_cmd_auto_invalid_actions(
    ctl: ModuleType, capsys: pytest.CaptureFixture[str]
) -> None:
    assert ctl.cmd_auto_switch({}, ["bad-action"]) is False
    assert "Usage: monitor-ctl auto-switch" in capsys.readouterr().err
    assert ctl.cmd_auto_bt({}, ["bad-action"]) is False
    assert "Usage: monitor-ctl auto-bt" in capsys.readouterr().err
