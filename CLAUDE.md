# Working on this repo

A small setup bundle that runs [Tupi VINS](https://github.com/VultureAI-LA/tupi_vins) live on a RealSense D455 on an Apple
Silicon Mac. Start with [README.md](README.md). [notes/macos-gotchas.md](notes/macos-gotchas.md) explains why each piece exists.

## Checks
There is no test suite. These only catch typing mistakes:

```bash
for f in scripts/*; do bash -n "$f"; done
python3 -m json.tool config/d455_direct_rgb.json > /dev/null
```

The real check is `tupivins-start` on a Mac with a D455 plugged in: the bridge starts, zstudio connects, the `d455` preset
initializes, and Ctrl+C leaves no bridge process behind.

## Rules
- Both scripts use `sudo`. Keep what runs as root as small as possible, and say in the README what each `sudo` is for.
- Don't hard-code library versions or Homebrew paths. The stub installer reads them from the installed program with `otool`.
- Keep Tupi VINS itself out of this repo. Fixes to it belong upstream.
- When you find another macOS problem, add the symptom, the cause and the fix to the notes.

## What counts as done
- Say plainly if the change was not run on a Mac with a D455. A syntax check is not a test.
- Commits are authored by the person you're working for, under their own GitHub account. Only Mark's go under parall3led.
  Before your first commit, `gh api user --jq .login` shows whose session this is. Set `git config user.name` and `user.email` to match.
  If you can't tell, ask. No co-author trailers.
