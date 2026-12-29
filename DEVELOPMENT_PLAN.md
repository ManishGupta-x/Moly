# Development plan

What to build is in the [product spec](couple_companion_product_spec.md) and [Plan.md](Plan.md). This file only says in which order, and when a phase is finished. Open work is in [TASKS.md](TASKS.md).

| Phase | Result | Finished when | State |
|---|---|---|---|
| 0 Foundation | Repository, theme pipeline, artwork, local environment, contracts | A fresh checkout starts with one command and holds no secrets | done |
| 1 Core backend and app shell | Sign-in, characters, pairing, statuses, responses | Both people confirm. A third account is refused everywhere | done |
| 2 Technical proof | Native widget shows the partner's moment without the app running | The twelve criteria in spec §18 | **Android met, iOS open** |
| 3 Complete MVP | Account deletion and export, push, remaining settings, instrumented tests | A new couple can use it for a week without help | next |
| 4 Hardening | Real devices, battery saver, large text and screen reader with real people, privacy review | Update times and misses are written down per device | |
| 5 Private beta | Signed builds, monitoring, support | Owner's decision | |

**Stop rule (from Plan.md §7):** work stops if an unrelated person can read a moment, a routine change causes a visible alert, or the basic loop fails in either direction.

## Biggest risks

1. **Widgets update late.** The systems decide, not the app. Every widget therefore shows a time, and nothing promises speed. The open question is whether couples find 30 to 60 minutes good enough without push.
2. **iOS is untested.** The Swift code may need fixes, and the widget needs a Mac, an Apple account and a real iPhone.
3. **A phone's home screen is semi-public.** The partner can be hidden per phone. Lock-screen behaviour must be tested before it is offered.
4. **The name.** "Moly" has not been checked against app stores and trademarks.
