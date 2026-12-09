# Practice 15 — Interview Day · Nematullah Mirzayee

Everything for Practice 15 in one place. Copy the contents of this folder into the **root of the Lab 2 repository** (`cinema-club`), so `README.md`, `NOTES.md`, `INTERVIEW.md`, `docs/` and `warmups/` sit next to `lib/`, `test/` and `pubspec.yaml`.

## What is here

| Requirement | File | Status |
|---|---|---|
| Lab 2 README from the starter (screenshots, run lines with USE_FAKES, 5-line architecture, test count, team table) | `README.md` | ready, add the 2 screenshots and the test count |
| CV, one page, project paragraph with a link, skills split keep / learning | `docs/cv.pdf` (source: `docs/cv-source.html`) | ready |
| 20 answers in three sentences, each naming a file; starred ones; three stories | `INTERVIEW.md` | ready, add stars after pair practice |
| Three warm-ups committed at the 20-minute mark | `warmups/warmup1_counter`, `warmup2_list`, `warmup3_form` | code ready |
| 90-second notes, "what would you ask first" answers, recording notes, warm-up timings | `NOTES.md` | template, fill the `[ ]` fields |

## Still to do yourself (cannot be done from a file)

- [ ] **Screenshots:** take the list screen and the offline/error screen, save as `docs/list.png` and `docs/offline.png`
- [ ] **Test count:** run `flutter test` in Lab 2, replace `[N]` in `README.md`
- [ ] **Check the file paths in `INTERVIEW.md`** match your real Lab 2 files
- [ ] **Replace the bug story** in `INTERVIEW.md` with a bug you really had
- [ ] **Warm-ups:** in each folder run `flutter create . --platforms=android` then `flutter test`
- [ ] **GitHub profile:** real name, photo, bio `Flutter developer · KBTU · 2026`, pin `cinema-club` + one more repo
- [ ] **Repo settings:** name `cinema-club`, one-sentence description, topics `flutter`, `dart`, `provider`, public
- [ ] **Release:** `v1.0.1` with the arm64 APK attached, version from pubspec in the title
- [ ] **Secrets check** prints nothing:
      `git log --all --diff-filter=A --name-only | grep -E 'key\.properties|\.jks|\.keystore'`
- [ ] **People:** 90-s review of your profile + a classmate's, CV sent to 2 people, 10 pair rounds, 5 recorded answers, warm-up 2 again after 2 days, one story told to the group (< 90 s), then fill `NOTES.md`

## Upload — commit level by level (the contribution graph counts)

```bash
cd path/to/cinema-club
# copy this folder's contents here, then:
git add README.md && git commit -m "docs: README for reviewers (run, architecture, team)"
git add docs/cv.pdf docs/cv-source.html && git commit -m "docs: one-page CV"
git add INTERVIEW.md && git commit -m "docs: interview answers and three stories"
git add warmups && git commit -m "warmups: three 20-minute live-coding exercises"
git add NOTES.md PRACTICE15_CHECKLIST.md && git commit -m "docs: practice 15 notes"
git push
```

If you'd rather not publish the CV, delete `docs/cv.pdf` before committing and put a private link in `NOTES.md` instead (the practice allows either).
