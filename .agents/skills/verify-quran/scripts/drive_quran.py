#!/usr/bin/env python3
"""Zero-dependency Python HTTP client for Flutter Driver (ext.flutter.driver)
and _flutter.screenshot over the local Dart VM Service."""

import base64
import json
from pathlib import Path
import sys
import urllib.parse
import urllib.request


def get_json(url: str, timeout: float = 15.0) -> dict:
    with urllib.request.urlopen(url, timeout=timeout) as resp:
        data = json.loads(resp.read().decode("utf-8"))
    if "error" in data:
        raise RuntimeError(f"VM Service error: {json.dumps(data['error'])}")
    return data


def get_main_isolate_id(vm_url: str) -> str:
    data = get_json(f"{vm_url.rstrip('/')}/getVM")
    for iso in data.get("result", {}).get("isolates", []):
        if not iso.get("isSystemIsolate", False):
            return iso["id"]
    raise RuntimeError("No running application isolate found.")


def call_driver(vm_url: str, isolate_id: str, params: dict, timeout: float = 15.0) -> dict:
    q = {"isolateId": isolate_id, **params}
    url = f"{vm_url.rstrip('/')}/ext.flutter.driver?{urllib.parse.urlencode(q)}"
    data = get_json(url, timeout=timeout)
    res = data.get("result", {})
    if res.get("isError"):
        raise RuntimeError(f"Flutter Driver error: {res.get('response')}")
    return res.get("response", {})


def arg(args: list[str], name: str, default: str | None = None) -> str | None:
    if name in args:
        idx = args.index(name)
        if idx + 1 < len(args):
            return args[idx + 1]
    return default


def finder_params(args: list[str]) -> dict:
    if (v := arg(args, "--key")) is not None:
        return {"finderType": "ByValueKey", "keyValueString": v, "keyValueType": "String"}
    if (v := arg(args, "--text")) is not None:
        return {"finderType": "ByText", "text": v}
    if (v := arg(args, "--tooltip")) is not None:
        return {"finderType": "ByTooltipMessage", "text": v}
    if (v := arg(args, "--type")) is not None:
        return {"finderType": "ByType", "type": v}
    raise SystemExit("Provide one of --key, --text, --tooltip, or --type.")


def main() -> None:
    args = sys.argv[1:]
    if not args:
        raise SystemExit(
            "Usage: drive_quran.py <health|tap|fill|wait-for|wait-absent|get-text|screenshot|tree> --vm-url <http://...> [options]"
        )

    cmd = args[0]
    vm_url = arg(args, "--vm-url")
    if not vm_url:
        raise SystemExit("Missing --vm-url")
    timeout_sec = int(arg(args, "--timeout", "10") or "10")
    timeout_ms = str(timeout_sec * 1000)

    iso = get_main_isolate_id(vm_url)

    if cmd == "info":
        resp = call_driver(
            vm_url,
            iso,
            {"command": "request_data", "message": "info", "timeout": timeout_ms},
            timeout_sec + 5,
        )
        print(resp.get("message", ""))
        return

    if cmd == "screenshot":
        out_path = arg(args, "--path")
        if not out_path:
            raise SystemExit("Missing --path")
        resp = call_driver(
            vm_url,
            iso,
            {"command": "request_data", "message": "screenshot", "timeout": timeout_ms},
            timeout_sec + 5,
        )
        b64 = resp.get("message", "")
        if not b64:
            raise RuntimeError(f"Empty screenshot payload: {resp}")
        raw = base64.b64decode(b64)
        p = Path(out_path)
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_bytes(raw)
        print(f"screenshot={p} ({len(raw)} bytes)")
        return

    if cmd == "health":
        resp = call_driver(vm_url, iso, {"command": "get_health", "timeout": timeout_ms}, timeout_sec + 5)
        status = resp.get("status", "unknown")
        print(f"health={status}")
        if status != "ok":
            sys.exit(1)
    elif cmd == "tap":
        f = finder_params(args)
        call_driver(vm_url, iso, {"command": "waitFor", "timeout": timeout_ms, **f}, timeout_sec + 5)
        call_driver(vm_url, iso, {"command": "tap", "timeout": timeout_ms, **f}, timeout_sec + 5)
        print("tapped")
    elif cmd == "fill":
        value = arg(args, "--value", "") or ""
        f = finder_params(args)
        call_driver(vm_url, iso, {"command": "waitFor", "timeout": timeout_ms, **f}, timeout_sec + 5)
        call_driver(vm_url, iso, {"command": "tap", "timeout": timeout_ms, **f}, timeout_sec + 5)
        call_driver(vm_url, iso, {"command": "enter_text", "text": value, "timeout": timeout_ms}, timeout_sec + 5)
        print(f"filled={len(value)}")
    elif cmd == "wait-for":
        f = finder_params(args)
        call_driver(vm_url, iso, {"command": "waitFor", "timeout": timeout_ms, **f}, timeout_sec + 5)
        print("found")
    elif cmd == "wait-absent":
        f = finder_params(args)
        call_driver(vm_url, iso, {"command": "waitForAbsent", "timeout": timeout_ms, **f}, timeout_sec + 5)
        print("absent")
    elif cmd == "get-text":
        f = finder_params(args)
        call_driver(vm_url, iso, {"command": "waitFor", "timeout": timeout_ms, **f}, timeout_sec + 5)
        resp = call_driver(vm_url, iso, {"command": "get_text", "timeout": timeout_ms, **f}, timeout_sec + 5)
        print(resp.get("text", ""))
    elif cmd == "tree":
        resp = call_driver(vm_url, iso, {"command": "get_render_tree", "timeout": timeout_ms}, timeout_sec + 5)
        content = resp.get("tree", "")
        out_path = arg(args, "--path")
        if out_path:
            p = Path(out_path)
            p.parent.mkdir(parents=True, exist_ok=True)
            p.write_text(content, encoding="utf-8")
            print(f"tree={p} ({len(content)} chars)")
        else:
            print(content)
    else:
        raise SystemExit(f"Unknown command: {cmd}")


if __name__ == "__main__":
    main()
