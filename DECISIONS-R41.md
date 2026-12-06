# Round 41 decisions — Threads "could not process the media" retries by itself (v0.31.2)

Eric (2026-12-06): two Threads posts (vid 2 v1 on 2 Dec, poosh 5 v3 on 4 Dec) ended `failed` with "Threads could not
process the media, please check the media format and try again" and never retried. 43 of the last 45 Threads posts
from the same render pipeline went out, and the same files posted on Threads on other days, so it is Threads' own
processing failing now and then, not the file.

Cause: the fix for exactly this error (15 Nov, "Threads could not process the media retries by itself with fresh
media", DECISIONS-R22 D27 amendment) was reviewed and merged into a local integration branch, but that branch never
reached `main`, so no build ever shipped it. The installed classifier still read the sentence's "format" as a size or
format veto (`sizeOrFormat`), so the post stayed with Eric and Doctor showed `posts.failed`.

1. **Ship the 15 Nov fix as it was reviewed.** On Threads only, Postiz's generic sentence (what it writes when Threads'
   media container ends in ERROR or EXPIRED without a reason) reads as **media**: the post retries with its media
   uploaded again, on the usual no-cap backoff (+1 h, +6 h, then Threads' slot every day). The sentence is cut out
   first and what's left is read on its own (review fix): a real reason after it ("…: unsupported codec", "…: file
   exceeds 1GB", a permission, a 400) stays with Eric, an expired token waits for the channel's sign-in, and a duplicate
   or a policy word anywhere still stays. Spaces and line breaks inside the sentence don't matter. Other platforms read the same words as before. Why: Eric's standing rule
   (R22) is that a failure the app can fix never asks for him, with no retry cap; the diagnosis's "one retry, then fail"
   is overruled by that rule.
2. **The two failures already sitting there re-queue by themselves on the first tick after the update.** The engine's
   retry step already re-reads every unhandled Postiz failure with the current reading (built for failures an older
   build left, R22 F3), records it and makes the attempt on Threads' next slot at least an hour out. Nothing new was
   added for them, and no `djq fixed` is needed. Why: Queue is the final approval (R13); these posts were approved and
   meant to go out. If Eric doesn't want one, `djq skip <post>` on its retry stops it.
3. **No new UI.** Every screen, Doctor, the badges, `djq posts --problems` and `djq postiz status` already take the one
   reading (`PostizService.classify`) through `retryIsComing`/`pendingRetry`, so they all switch from a red Problem to the
   calm *Retrying …* chip and Doctor's `postiz.auto_retry` (info) together. Surfaces checked: Calendar (Day, 3 Day, Week),
   Posts (Scheduled, Problems, inspector), menu bar, attention card, Doctor, `djq status/posts/postiz status`.
4. **Sample data:** the Postiz sample's Threads failure now carries this sentence, and a new shot `r41-threads-retrying`
   (the last of `r9retry`: it ends the sample's Threads sign-in outage) shows it in Posts → Scheduled: a calm *Retry
   waits* chip (the sample has another post of that version still sending), the error behind Details, one fewer
   Problem.
5. **The bt709 colour-tag cleanup is not done.** The 5 Nov Mix Session sources are 10-bit HEVC HLG / BT.2020 (real
   HDR), not 8-bit SDR. Renders convert them to 8-bit without tone mapping, so the HLG transfer and BT.2020 primaries
   tags describe the pixels better than bt709 would; the `-colorspace bt709` matrix tag is the inaccurate one. Retagging
   to bt709 would make HLG-aware players show them differently, and a correct fix (tone-map HLG to SDR BT.709) changes
   how every HDR-sourced render looks. Why skipped: not low-risk, and the tags didn't cause the failures (the same
   renders post fine). Left for a round of its own if Eric wants it.
6. **Tests:** `R41ThreadsMediaRetryTests`: the container texts; a Threads failure left the way v0.31 left it (no retry
   record, a Problem, Doctor `posts.failed`) re-queues on the next tick with a live attempt at least an hour out, no
   Problem, the media uploaded again and Doctor `postiz.auto_retry`; what follows the sentence keeps its own reading; a
   real codec reason still stays. The container-text and pickup tests fail on v0.31.1's classifier (the codec test
   passes there too, as it should).
