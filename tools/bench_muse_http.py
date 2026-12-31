#!/usr/bin/env python3
"""SAKPUNG Muse-Glimmer 1.5 30B — Self-Contained OpenAI HTTP Benchmark Tool.

Measures single-request (c=1) generation speed (tok/s) and greedy output
SHA-16 fingerprint against a running SAKPUNG HTTP bridge (default http://127.0.0.1:8765).
Uses Python standard library only.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import time
import urllib.request
from typing import Any, Dict, List

PROMPTS = [
    "Explain in clear technical detail how paged KV caching reduces memory fragmentation during long-context autoregressive decoding.",
    "Write a concise Python function that merges overlapping intervals and explain its time and space complexity.",
    "한국어로 현대 GPU 추론 엔진에서 Speculative Decoding이 단일 요청 생성 속도를 높이는 원리를 핵심만 정리해 주세요.",
    "List five practical checklist items for auditing an open-source release package before publishing weights and binaries.",
]


def http_json(url: str, payload: Dict[str, Any] | None = None, timeout: float = 300.0) -> Dict[str, Any]:
    data = json.dumps(payload).encode("utf-8") if payload is not None else None
    headers = {"Content-Type": "application/json"} if data is not None else {}
    req = urllib.request.Request(url, data=data, headers=headers)
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        return json.loads(resp.read().decode("utf-8"))


def run_suite(base_url: str, temperature: float, max_tokens: int) -> Dict[str, Any]:
    total_tok = 0
    total_sec = 0.0
    h = hashlib.sha256()
    per_prompt: List[Dict[str, Any]] = []

    for idx, prompt in enumerate(PROMPTS, 1):
        body = {
            "model": "sakpung-muse-glimmer-1.5-30b",
            "messages": [{"role": "user", "content": prompt}],
            "max_tokens": max_tokens,
            "temperature": temperature,
            "top_p": 1.0 if temperature == 0.0 else 0.88,
            "top_k": 1 if temperature == 0.0 else 20,
            "stream": False,
        }
        t0 = time.perf_counter()
        res = http_json(f"{base_url}/v1/chat/completions", body)
        dt = time.perf_counter() - t0
        msg = res["choices"][0]["message"].get("content", "")
        usage = res.get("usage", {})
        ctok = int(usage.get("completion_tokens", 0))
        tps = ctok / dt if dt > 0 else 0.0
        h.update(msg.encode("utf-8"))
        h.update(b"\n---\n")
        total_tok += ctok
        total_sec += dt
        per_prompt.append({"prompt_id": idx, "completion_tokens": ctok, "sec": round(dt, 3), "tok_s": round(tps, 2)})
        print(f"  [T={temperature:.2f} P{idx}] {ctok:4d} tok in {dt:6.2f} s -> {tps:6.2f} tok/s", flush=True)

    return {
        "temperature": temperature,
        "total_tokens": total_tok,
        "total_sec": round(total_sec, 3),
        "wall_tok_s": round(total_tok / total_sec, 2) if total_sec > 0 else 0.0,
        "sha16": h.hexdigest()[:16],
        "per_prompt": per_prompt,
    }


def main() -> int:
    ap = argparse.ArgumentParser(description="Benchmark SAKPUNG Muse-Glimmer OpenAI HTTP endpoint (c=1)")
    ap.add_argument("--url", default="http://127.0.0.1:8765", help="Base server URL")
    ap.add_argument("--max-tokens", type=int, default=384, help="Max completion tokens per prompt")
    ap.add_argument("--skip-t035", action="store_true", help="Run T=0 greedy suite only")
    ap.add_argument("--out", default="", help="Optional JSON output path")
    args = ap.parse_args()

    base = args.url.rstrip("/")
    health = http_json(f"{base}/health", timeout=10.0)
    print(f"[HEALTH] status={health.get('status')} kv_global={health.get('kv_global_tokens')} (vram={health.get('kv_vram_tokens')}, host={health.get('kv_host_tokens')})", flush=True)

    report: Dict[str, Any] = {"health": health, "t0_greedy": run_suite(base, 0.0, args.max_tokens)}
    print(f"[SUMMARY T=0.00] wall={report['t0_greedy']['wall_tok_s']} tok/s | tokens={report['t0_greedy']['total_tokens']} | sha16={report['t0_greedy']['sha16']}", flush=True)

    if not args.skip_t035:
        report["t035_sampling"] = run_suite(base, 0.35, args.max_tokens)
        print(f"[SUMMARY T=0.35] wall={report['t035_sampling']['wall_tok_s']} tok/s | tokens={report['t035_sampling']['total_tokens']} | sha16={report['t035_sampling']['sha16']}", flush=True)

    if args.out:
        with open(args.out, "w", encoding="utf-8") as fp:
            json.dump(report, fp, ensure_ascii=False, indent=2)
        print(f"[SAVED] {args.out}", flush=True)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
