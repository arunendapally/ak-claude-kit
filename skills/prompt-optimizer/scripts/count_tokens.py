#!/usr/bin/env python3
"""Count tokens in one or more text files (or stdin).

Used by the prompt-optimizer skill to report an accurate before/after token
delta. Runs as a script so its source never enters the context window.

Usage:
    python count_tokens.py before.txt after.txt
    python count_tokens.py prompt.txt
    cat prompt.txt | python count_tokens.py

Uses tiktoken when available for an accurate count. Falls back to a
character/word heuristic otherwise, and says which method it used so the
number is never reported as more precise than it is.
"""

import sys
import re

def count_tiktoken(text):
    try:
        import tiktoken
    except ImportError:
        return None
    try:
        enc = tiktoken.get_encoding("cl100k_base")
        return len(enc.encode(text))
    except Exception:
        return None


def count_heuristic(text):
    """Blend word and character estimates.

    English averages ~0.75 words per token and ~4 chars per token. Averaging
    both keeps code and prose from skewing the estimate too far in either
    direction -- code has short tokens, prose has long words.
    """
    words = len(re.findall(r"\S+", text))
    chars = len(text)
    return round((words / 0.75 + chars / 4) / 2)


def count(text):
    exact = count_tiktoken(text)
    if exact is not None:
        return exact, "tiktoken (accurate)"
    return count_heuristic(text), "heuristic (approximate)"


def main():
    paths = sys.argv[1:]

    if not paths:
        text = sys.stdin.read()
        n, method = count(text)
        print(f"{n} tokens  [{method}]")
        return

    results = []
    method = ""
    for p in paths:
        try:
            with open(p, encoding="utf-8") as f:
                text = f.read()
        except OSError as e:
            print(f"error: {p}: {e}", file=sys.stderr)
            sys.exit(1)
        n, method = count(text)
        results.append((p, n))

    width = max(len(p) for p, _ in results)
    for p, n in results:
        print(f"{p:<{width}}  {n:>6} tokens")

    if len(results) == 2:
        before, after = results[0][1], results[1][1]
        delta = after - before
        pct = (delta / before * 100) if before else 0.0
        arrow = "saved" if delta < 0 else "added"
        print(f"\n{before} -> {after}  ({arrow} {abs(delta)} tokens, {abs(pct):.0f}%)")

    print(f"\n[{method}]")


if __name__ == "__main__":
    main()
