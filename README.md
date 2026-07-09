
# Real Soccer Simulator 5D — RSS5D Lab

A simulation-first prototype for an idle/evolution soccer sandbox.

The goal is not to build the full game yet.

The goal is to build a small custom match/evolution engine where players, teams, traits, training, and environments can eventually produce emergent soccer stories.

## Current milestone

Build a visible 3v3 match sandbox:

- 3 blue players vs 3 red players

- 1 ball

- simple movement

- simple possession

- simple pass/dribble/shoot choices

- match log

- readable outcomes

## Architecture

- `engine/` — generic game-loop, rendering, input, physics, math, debug helpers

- `simulation/` — soccer/evolution/world simulation systems

- `game/` — Godot scenes, UI, saves, data, assets

- `docs/` — design and architecture notes

- `tools/` — future custom tools

- `tests/` — future tests

- `scripts/` — local helper scripts

