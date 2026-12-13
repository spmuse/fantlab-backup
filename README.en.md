# FantLab Backup

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Python 3.12](https://img.shields.io/badge/python-3.12-blue.svg)](https://www.python.org/)
[![No dependencies](https://img.shields.io/badge/dependencies-none-brightgreen.svg)](#requirements)

Back up a FantLab user's ratings and reviews to dated, verifiable snapshots.

**FantLab has no export button.** If FantLab ever goes down, changes its layout, or you just want your own copy of years of ratings and reviews, there is no built-in way to get them out. This script is that way out: it fetches your public ratings list and public reviews list and stores them as JSON and CSV, together with the raw HTML.

Each run checks its own counts against the totals FantLab reports, so a bad run fails loudly instead of writing a bad snapshot.

> 🇷🇺 Русская версия — [README.md](README.md). This file is the English version.

## What gets backed up

- Every rating: work, authors, type, year, score, date rated, and whether a review exists.
- Every published review, with its full text, date, and score.
- A diff against the previous snapshot: new, changed, and removed ratings and reviews.

Unpublished review drafts are not included: they live behind login and are not part of the public lists.

## Quick start

```sh
git clone https://github.com/spmuse/fantlab-backup.git
cd fantlab-backup
python3 scripts/fantlab_backup.py --user-id YOUR_ID --dry-run
python3 scripts/fantlab_backup.py --user-id YOUR_ID
```

`--user-id` is the numeric id in the profile URL (`https://fantlab.ru/user54173` → id `54173`) and is required; `--username` is the FantLab login, used only for display and for matching the review byline, and is optional. No user is hard-coded in the script: anyone can back up their own account by passing their own id.

Example with a real id:

```sh
python3 scripts/fantlab_backup.py --user-id 54173 --username webstranger --dry-run   # fetch and verify, write nothing
python3 scripts/fantlab_backup.py --user-id 54173 --username webstranger             # write a dated snapshot
```

## Install as an agent skill

```sh
npx skills add spmuse/fantlab-backup
```

Works with Claude Code, Codex, Cursor and other agents supported by skills.sh. The script also runs standalone with Python 3.12, standard library only.

## Requirements

- Python 3.12, standard library only. No third-party packages, no sign-in.

## What a snapshot contains

Snapshots go under `snapshots/<YYYY-MM-DD>/` and contain:

- `ratings.json` and `ratings.csv` — all ratings
- `reviews.json` — all reviews with full text
- `profile.json` — the totals reported by FantLab at backup time
- `diff.json` — new, changed, and removed items since the previous snapshot
- `raw/` — the fetched HTML, for re-parsing later

Exit codes: 0 ok, 1 fetch or parse failure, 2 verification mismatch (collected counts do not match FantLab's totals). On a mismatch nothing is written to a snapshot directory; diagnostics go to `snapshots/failed/`.

## Scheduling

A weekly run is enough for most readers. Example cron entry (weekly, Monday morning):

```cron
0 9 * * 1 python3 /path/to/fantlab-backup/scripts/fantlab_backup.py --user-id YOUR_ID
```

## How it works — and how it treats FantLab gently

- Ratings come from `https://fantlab.ru/user<id>/marks`, 200 rows per page, sorted by date (`sort=date`).
- Reviews come from `https://fantlab.ru/user<id>/responses`, 50 per page, with the full text inline in the list.
- Requests are paced at about one per 1.2 seconds, with retries for transient errors, and the run stops if the site starts returning errors.
- Only public lists are fetched. No login, no password, no private data, no unpublished drafts.

## Also a skill for AI agents (Muse, OpenClaw, Hermes, Claude Code, Codex, OpenCode, Aider, etc.)

`SKILL.md` (with YAML metadata in its frontmatter) describes the same backup as a reusable skill for AI agents: collect a snapshot, verify it against FantLab's totals, store it under a dated folder, and diff it against the previous one. If you use one of these agents, the skill is the documented way to run it; the script works on its own too.

## Limitations

- Public ratings and published reviews only. Bookshelves, annotations, and unpublished drafts are not backed up.
- If FantLab changes its page layout, a run will fail verification instead of silently writing wrong data — that is intentional. Please open an issue with the date and the error.

## See also

- [Time-Aware Rating](https://github.com/spmuse/time-aware-rating) — the companion skill: it ranks your book series by time-aware rating (the last book's rating × a recency coefficient) and finds books similar to a given book, using the `ratings.json` snapshot this backup produces. Backup first, then rank.

## License

MIT. See `LICENSE`.