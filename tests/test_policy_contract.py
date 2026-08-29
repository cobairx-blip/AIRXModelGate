from pathlib import Path

import yaml

ROOT = Path(__file__).resolve().parents[1]
POLICY = yaml.safe_load((ROOT / "config" / "policy.example.yml").read_text(encoding="utf-8"))
ALLOWLIST = yaml.safe_load((ROOT / "config" / "models.allowlist.yml").read_text(encoding="utf-8"))["models"]


def test_all_routes_use_allowlisted_models() -> None:
    for alias, route in POLICY["routes"].items():
        model_ids = [route["primary_model"], *route.get("fallback_models", [])]
        assert model_ids, alias
        for model_id in model_ids:
            assert model_id in ALLOWLIST, f"{alias}: {model_id} missing from allowlist"


def test_free_only_routes_never_reference_paid_models() -> None:
    for alias, route in POLICY["routes"].items():
        if route["mode"] != "free_only":
            continue
        model_ids = [route["primary_model"], *route.get("fallback_models", [])]
        assert all(ALLOWLIST[model_id]["class"] == "free" for model_id in model_ids), alias


def test_paid_routes_have_explicit_caps() -> None:
    for alias, route in POLICY["routes"].items():
        if route["mode"] != "paid_capped":
            continue
        profile = POLICY["key_profiles"][route["key_profile"]]
        assert profile["allow_paid"] is True, alias
        assert profile["daily_paid_usd"] > 0, alias
        assert profile["monthly_paid_usd"] > 0, alias
