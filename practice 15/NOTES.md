# NOTES.md — Practice 15: Interview Day

Fields in `[brackets]` are filled in during or after doing the step for real (timer, classmate, phone).

## Level 1 — Ninety seconds on GitHub

### Checklist (done in this order)
- [ ] Profile: real name, photo, bio `Flutter developer · KBTU · 2026`
- [ ] Pinned: `cinema-club` + `[second repo, e.g. warmups]`
- [ ] Repo renamed to `cinema-club` (Settings → Repository name); description: *Dorm movie nights: TVmaze catalogue, MockAPI RSVPs, offline cache — Flutter*
- [ ] Topics: `flutter`, `dart`, `provider`; visibility: public
- [ ] README from the starter (two screenshots in `docs/`, USE_FAKES line, five-line architecture, test count, team table)
- [ ] Top of the tree shows `lib/features/`, `lib/core/`, `test/` — no `build/`
- [ ] Secrets check returns nothing:
      `git log --all --diff-filter=A --name-only | grep -E 'key\.properties|\.jks|\.keystore'`
- [ ] Release `v1.0.1 (1.0.1+2)` with `app-arm64-v8a-release.apk` attached

### Contribution graph
[If the last two months are mostly one green square:] A reviewer concludes the project was written in one push at the deadline — or copied in — and that I don't commit as I work. From this practice on, each level is its own commit, the same day it is done.

### My profile, 90 s in a private window
- Saw: [ ]
- Did not see: [ ]

### Classmate's profile — [name]
- Saw / missed: [ ]
- What I'd ask them first (three sentences, told to them): [ ]

## Level 2 — CV
- `docs/cv.pdf` committed (one page). Random-word test: [word picked] → [5 min with a file open? yes / moved to "learning"]
- Person who hires developers — [name, role] — would ask first: "[ ]"
- Person who does not — [name] — would ask first: "[ ]"

## Level 3 — Twenty questions
- Pair rounds: 10 each with [partner]. Starred: Q[ ], Q[ ], Q[ ]
- Recording notes: see bottom of INTERVIEW.md

## Level 4 — Warm-ups (20 min each, timer on)
Code is in `warmups/`; each folder committed when the timer stopped.

| Warm-up | How far in 20 min | Where I stalled | What I say at minute 18 |
|---|---|---|---|
| 1 counter + provider + 2nd screen | [ ] | [ ] | "Both screens watch one model; next I'd add a unit test for increment/decrement — want me to start?" |
| 2 list, 4 states, fake that fails | [ ] | [ ] | "The model is plain Dart, so I'd test loading → error → retry → data without a widget — want me to write that?" |
| 3 form, validators, unit test | [ ] | [ ] | "The rule is a plain function and already tested; I'd add a widget test that taps Submit with an empty form." |

### Warm-up 2, twice
- Attempt 1 ([date]): [ ] min
- Attempt 2 ([date + 2 days], without looking): [ ] min
- **Difference: [ ] min**

## Level 5 — Story told to the group
- Story: [bug / decision / differently] · time: [ ] s (target < 90 s)
