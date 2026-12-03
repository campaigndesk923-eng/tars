# TARS campaign desk: how it is built (plain words)

**One page, one job.** A single web page (index.html) on GitHub Pages. It holds no member data and no secrets. Each person opens it, types the backend address and passcode once, and the page then reads and writes data through that backend.

## Layers (data, logic, screen kept apart)
1. **Data layer (Store).** Only this part talks to the backend. Screens never call the backend directly. Today the Store talks to a Google Apps Script that keeps the data in a Google Sheet. A second Store for Supabase can be swapped in without touching any screen.
2. **Logic.** Plain functions that turn data into answers: who to call next, counts, filters, the focus list, the merge plan. They read the same in-memory lists (M = members, TG = marks), so every screen shows the same numbers.
3. **Screens.** Home, People, WhatsApp, Email, Voting day, Numbers, Undo history, Setup, Help. Screens only draw what the logic returns.

## Single source of truth
Members (M) and marks (TG) live in one place in memory and in the backend. Home, People, Numbers and Voting day all read them. There is no second copy that can disagree.

## Saving safely when many people work at once
- Every mark is saved to a local queue first, then sent. Failures stay in the queue and retry.
- After each save the app re-reads the server. If a mark is missing (another person's save overwrote it), it re-sends it until the server shows it. Each mark carries a timestamp so a newer change from someone else always wins.
- Tested with 10 simultaneous sessions, 250 marks with notes, a server that loses writes on purpose and refuses 5% of requests: all 250 marks kept, same counts on every screen.

## Importing a new member file
Never replaces. It matches by member ID, then by phone and name. It adds new people at the end, updates changed details, removes nobody, and never touches marks, notes or history. A preview ("N new, N updated, 0 removed") comes first, and a backup is taken before the merge.

## Safety nets
Undo history (last 60 changes), daily automatic backup to a Google Sheet tab, a full backup file you can download and restore, and a typed phrase plus backup before any delete-everything.

## Access
The backend rejects every request without the passcode. The GitHub repo is public but contains only the page, a version file and this note.

## Release checklist (run before every publish)
1. Two-user and ten-user save tests pass.
2. Screen tests: Home, People, filters, toggles, downloads, merge, templates, undo, phone and laptop widths, no horizontal scroll.
3. Test with the AI switched off: no errors.
4. Publish, then check the live page hash and that all screens open.
5. Rollback = publish the previous commit's index.html.

## Known weak points
- The Google Sheet backend allows roughly 30 simultaneous requests. Beyond that it refuses; the app keeps marks on the device and retries, so nothing is lost but saves arrive later.
- The backend is not versioned in this repo; its code lives in Google Apps Script.
- Marks are stored by position in the member list, which is why merging only appends.
