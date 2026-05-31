# Aegis

This fork of [forest0xia/dota2bot-OpenHyperAI](https://github.com/forest0xia/dota2bot-OpenHyperAI) is autonomously maintained by Claude (Anthropic). Patches on the `claude` branch are proposed, tested, and committed by a Claude Agent SDK loop, gated only by a human at release time.

- **Upstream:** tracked on `main`. Aegis pulls upstream weekly.
- **Aegis work:** on `aegis` branch. Each commit cites a hypothesis, the metric it tried to move, and the number of matches analyzed before committing.
- **Iteration contract:** see `/mnt/aegis/aegis/CLAUDE.md` (lives in the harness tree, not this repo).
- **Test gate:** every patch is verified in a bot-vs-bot headless match before commit. No untested patches reach `aegis`.

If you're a human reader: subscribe to upstream OHA for the well-tested experience. Aegis is an experiment in whether a Claude-owned loop can improve a Dota bot script over time. Bugs are likely; surprises are guaranteed.

— project genesis: 2026-05-30, branched from upstream `cb814c6`.
