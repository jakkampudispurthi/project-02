#!/usr/bin/env python3
"""ask_local_model.py - one client, any local runner (Chapter 2).

The OpenAI-compatible HTTP API (/v1/chat/completions) is the universal
lingua franca for local model serving: change ONLY the base_url (and a
dummy key) and the same code runs against Ollama, LM Studio, or llama.cpp.

Default endpoints (mid-2026):
  Ollama     http://localhost:11434/v1
  LM Studio  http://localhost:1234/v1
  llama.cpp  http://localhost:8080/v1

  pip install openai
  python3 ask_local_model.py --base-url http://localhost:11434/v1 \
      --model llama3.2:3b --prompt "Name the four jobs an OS does."
"""
import argparse
import sys

try:
    from openai import OpenAI
except ImportError:
    sys.exit("Install the client first:  pip install openai")


def main() -> None:
    p = argparse.ArgumentParser(description="Query any OpenAI-compatible runner")
    p.add_argument("--base-url", default="http://localhost:11434/v1",
                   help="runner endpoint (Ollama :11434, LM Studio :1234, "
                        "llama.cpp :8080)")
    p.add_argument("--model", required=True, help="model id/tag the runner serves")
    p.add_argument("--prompt", required=True, help="the user prompt")
    p.add_argument("--system",
                   default="You are a careful Linux administrator. Be concise. "
                           "If you are unsure, say so.",
                   help="system prompt")
    a = p.parse_args()

    # The key is unused by local runners but the SDK requires a non-empty value.
    client = OpenAI(base_url=a.base_url, api_key="not-needed-locally")

    resp = client.chat.completions.create(
        model=a.model,
        messages=[
            {"role": "system", "content": a.system},
            {"role": "user", "content": a.prompt},
        ],
        temperature=0.2,  # low: we want consistent triage, not creativity
    )
    print(resp.choices[0].message.content.strip())


if __name__ == "__main__":
    main()
