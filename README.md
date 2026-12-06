# DJ Queue

A native macOS app that runs my DJ content pipeline: it turns raw 4K clips from a DJ set into vertical short-form videos, takes photo posts and carousels too, plans what posts where and when across six platforms, renders the final files in the background, and tracks every post — including missed slots, failures and copyright blocks.

Built for my own use as DJ Lovd (TikTok, Instagram, Facebook, YouTube Shorts, Threads, X). SwiftUI + AVFoundation + SQLite + ffmpeg, ~1,050 automated tests. Designed, specified and shipped with a team of AI coding agents that I directed — v1 in one day, then a full redesign the next — see [How it was built](#how-it-was-built).

![Queue](docs/media/queue.jpg)

## See it move

Recorded off screen from the app's own click-through checks: each frame is a real step the check clicks, types or scrubs through.

| Timed texts — add a second and third text, each with its own time and look | Playback — each text shows only in its own window |
|---|---|
| ![Adding timed texts in the editor](docs/media/timed-text.gif) | ![Scrubbing through a clip with three timed texts](docs/media/timed-text-playback.gif) |
| **⌘K — search everything** (a caption, a week, a setting) | **Captions on many clips at once** |
| ![Searching clips, weeks and settings from ⌘K](docs/media/search.gif) | ![Bulk caption dialog](docs/media/bulk-captions.gif) |
| **Caption in the editor** — template, hashtag groups, live preview | **Send to Queue** — the one step out of Edit |
| ![Editing a caption in the editor](docs/media/editor-caption.gif) | ![Sending a clip to the Queue](docs/media/send-to-queue.gif) |
| **Phone previews** — the real caption and handle on each platform's UI | **Preview equals export** — the editor canvas (left) beside frames of the rendered MP4 (right) at 2, 5, 7.5, 10 and 18 s |
| ![Platform previews: TikTok, Instagram, Facebook, YouTube, Threads, X](docs/media/platform-previews.gif) | ![Editor canvas beside the exported MP4 as timed texts come and go](docs/media/preview-vs-export.gif) |
| **Editor keys** (v0.13.0) — Space plays right after typing, ← → jump 2 s (5 s here), ↓ opens the next clip | **Arrow keys jump** — pick the step and try it on the strip, in Settings → Playback or beside Play |
| ![Space, arrow jumps and ↓ in the editor](docs/media/editor-keys.gif) | ![Settings → Playback, Arrow keys jump with its try-it strip](docs/media/settings-arrow-keys.jpg) |

**Bulk edits on versions (v0.14.0).** Bulk edits reach every version except captions, and the bulk dialogs say so. (v0.14.0's *Ready to repost* switch is gone since v0.29.0: see *Repostable clips and per-version Posts* below.)

| Bulk edits on clips with several versions | The Caption dialog says captions change on v1 only |
|---|---|
| ![Reset to defaults says what reaches every version](docs/media/bulk-versions.jpg) | ![Bulk caption dialog with the versions note](docs/media/bulk-caption-versions.jpg) |

**Every version is its own copy (v0.20.0).** A new version is a complete copy of the one it came from (every text with its timing, so a text that runs the whole clip still does, plus the caption) and then stands on its own: editing v1 never changes v2, and the other way round. A copy never carries *Ready to repost*. The clip's Title, crop, cover, size, markers and platforms stay shared by every version (and the trim, unless a version has its own: see below). Existing versions were separated without changing anything they show.

| A copy of v1 as v4, then v1 edited: v4 keeps what it had | The version list says what's shared |
|---|---|
| ![v1 copied as v4; editing v1 leaves v4 as it was](docs/media/version-copies.gif) | ![Versions list: each version is its own copy](docs/media/version-posts-list.jpg) |

**Caption defaults from the editor (v0.22.0).** At the foot of the editor's Caption section, *Make default for new clips…* lists this clip's caption template, hashtag groups (in order), extra hashtags, YouTube title template and the platforms it posts to. What differs from New clip defaults starts ticked; Make default saves the ticked parts, and the clip then reads Default. New clips start with it. Clips you already have keep exactly what they post, unless you turn on *Also update N clips that use the current defaults*; clips with scheduled or posted posts always keep theirs. A caption you typed yourself can't be a default (save it as a template first). One Undo takes it all back. The template menu's "Make … the default…" opens the same form.

| Tick what new clips start with, then Make default; Post to with the switch on | The form in dark |
|---|---|
| ![The Make default form in the Caption section: parts ticked, one unticked, saved, then Post to with Also update on](docs/media/caption-defaults.gif) | ![Make default for new clips with Post to ticked and the Also update switch on, dark mode](docs/media/caption-defaults-dark.jpg) |

**A trim per version (v0.23.0).** Trim v3 down to the part its words are about and only v3 changes: v1 and v2 keep their full length, and every version's texts count from its own start. The Trim field says whose trim the handles change, *v3 only* or *All versions*, and the timeline marks a version with its own trim. Renders, covers, the platform length checks and Postiz all use each version's own trim. Agents set it with `djq trim <clip> --in S --out S --version N`.

| Editing v3: the drag changes v3 only, v1 keeps its trim | *All versions* edits the trim the others share |
|---|---|
| ![Dragging v3's trim end; v1 keeps the shared trim](docs/media/version-trim.gif) | ![Trim switch on All versions, dark](docs/media/version-trim-dark.jpg) |

**Every version posts twice (v0.24.0; since v0.28.0 only on repostable clips, at the clip's count since v0.30.0).** Each version of a clip is its own post in the plan, and every version posts twice on each platform: v1 · 1 of 2, v2 · 1 of 2, then v1 · 2 of 2 and v2 · 2 of 2. Reposts go by count, never by views. Two posts of one clip are at least 2 days apart and a version waits a week before it posts again, so the Calendar goes round the clips and nothing posts back to back. Every Calendar card says which version post it is; the Queue keeps one card per clip, with the next version post on its date chip and the others as small tags with their day or *waiting*. Settings › Schedule has *Posts per version* and both gaps, and the editor's *Posts* row gives the version you're editing its own count (0 leaves it out). Long-form is never reposted. Agents use `djq post-count`, `djq posts-per-version` and `djq post-spacing`.

| Posts per version in Settings, a version's own count in the editor, then the Queue and the Calendar | The Queue: the next version post on the date chip, the rest waiting |
|---|---|
| ![Posts per version in Settings › Schedule, v2 set to 3 in the editor, the Queue card with its version posts, the Calendar week](docs/media/version-posts.gif) | ![Queue cards with Today · v1 · 1 of 2 and a v1 · 2 of 2 · waiting tag](docs/media/version-posts-queue.jpg) |
| **The Calendar week** — every card says its version post, repeats included | **Month** — the short form, "v1 2/2" |
| ![Calendar week with v1 · 1 of 2 and v1 · 2 of 2 under the titles](docs/media/version-posts-calendar.jpg) | ![Calendar month in dark with v1 1/2 and v1 2/2 on the chips](docs/media/version-posts-month.jpg) |

**Everything in the Queue has a day (v0.26.0).** Round 31 let a clip's second post and its later versions take days only a week ahead, so once the week filled up they all read *Not scheduled* while the weeks after stood empty. Now every post in the Queue gets a day at posts per day, however far out that is, and a clip's posts always go out in order (never *2 of 2* before *1 of 2*). A clip you send still goes out within about a week: from a week on it takes the day of the earliest repost that can still move, and that repost (with the clip's later posts) moves later. The next week, pinned days and set times never move for it.

| Every Queue card has a day: *No day yet 0* | The month filled with first posts and reposts |
|---|---|
| ![Queue with every clip dated and No day yet 0](docs/media/queue-every-day.jpg) | ![Calendar month in dark, every day filled](docs/media/queue-every-day-month.jpg) |

**The sort you pick is the order you see (v0.24.1).** On the Queue, *Worst → best* and *Best → worst* now order every clip by score, whether it already has a day or not, in all four layouts and under any search, filter or *Has a day · No day yet* chip. Unscored photos still come first, and ties go older set, part, then start time. Before, clips with a day stayed in calendar order, so since every version got its own day the sort barely showed. *Next post first* is the old view: posting order with each clip's place number. Every other list was checked too: Score's *Set order* now keeps each set together, and Edit, Library, Posts, the Calendar's platform filter and ⌘K already applied theirs.

| Next post first, then Worst → best and Best → worst, then *Has a day* | Best → worst in List, dark |
|---|---|
| ![The Queue in posting order, then sorted worst to best and best to worst](docs/media/queue-sort.gif) | ![The Queue list sorted best to worst in dark mode](docs/media/queue-sort-dark.jpg) |

**Post today always goes out (v0.25.0).** Post today is held back only when Postiz itself can't take the post, and the dialog says why. When every slot of the day has already gone out or is pinned (an evening Post today), the clip goes out now on its own, every platform at the next minute, and nothing else on the Calendar moves; a drag or *Move to…* onto that full today asks the same. The dialog lists each platform with when it goes out. YouTube is the one that can wait: Postiz's shared YouTube upload limit runs out at night and resets at midnight Pacific, so in those hours YouTube goes at 00:30 Pacific by itself and the dialog says so. A clip whose post already went out today is the one refusal left, and its reason sits in the dialog instead of behind *Why skipped*.

| Evening Post today: now on its own, YouTube waits for Postiz's quota, then a drag onto the full day | The same dialog in dark |
|---|---|
| ![Post today on a full evening: each platform right away, YouTube at 3:30 AM with the reason](docs/media/post-today.gif) | ![The Post today dialog in dark mode](docs/media/post-today-dark.jpg) |

**Repostable clips and per-version Posts (v0.30.0).** Each version posts once unless you say otherwise, in two layers. **The whole clip:** turn on *Repostable* at the top of the editor and pick a count (×2, ×3 …), or select clips on the Queue, Edit or Library (or right-click one, also on the Calendar and in ⌘K) and choose *Mark repostable ▸ ×2 … ×5*. Every version of the clip then posts that many times, spaced out. **One version:** its *Posts* follows the clip (*Clip setting*) until you change it; then it's that version's *Override* (Once, 5 times, Never …), and ↺ puts it back. *Mark not repostable* sends every version back to once, except the ones you overrode; reposts already planned come off and the Calendar closes up. Both bulk actions ask first and have Undo. Filters › Reposts shows *Repostable* or *Posts once*, and ⌘K finds "repostable". Agents use `djq reposts <clip> on 3|off`, `djq bulk repostable 3` and `djq post-count`.

| Mark repostable on the Queue asks first | The clip is Repostable ×3; v1 overrides it with 2 times |
|---|---|
| ![Mark 2 clips repostable? Each version 2 times, spaced out](docs/media/mark-repostable.jpg) | ![Editor: Repostable ×3 for the whole clip, v1 posts 2 times as an override](docs/media/repost-switch.jpg) |
| **Each version's Posts in the versions list** | **Filters › Reposts: Repostable** |
| ![Versions list with a Posts stepper on every version](docs/media/version-posts-list.jpg) | ![Edit filtered to repostable clips](docs/media/repostable-filter.jpg) |

**Pick which version posts first (v0.27.0).** Each clip's versions post in an order you set: the editor's version list shows them in that order with *1st*, *2nd*, *3rd*, and the ↑ / ↓ arrows (or *Post vN first* in a row's ⋯ menu) move one. Days already on the Calendar keep their dates and swap which version they carry, so the clip's next day goes out with the version you put first; a day that's today, has a set time, or is already in Postiz stays as it was. Every version's row says when it posts in one line, *Planned to post Tue 1 Dec 11:00 AM* or *Waiting for a day in the Queue*, with no platform list. Clips you removed on purpose (out of videos.json and excluded) leave Library › All and read *Removed* under Excluded instead of *File missing*. Agents use `djq version-order <clip> 2,1,3`.

| The version list: v2 moved first with ↑, then v1 down and back | Dark |
|---|---|
| ![The version list in posting order, v2 moved to 1st, each version with its planned time or waiting](docs/media/version-order.gif) | ![The version list in dark mode with v2 1st, v1 2nd, v3 3rd](docs/media/version-order-dark.jpg) |
| **Library › Excluded** — removed clips read *Removed*, not *File missing* | |
| ![Library Excluded filter with three removed quiz clips marked Removed](docs/media/library-removed.jpg) | |

**Photo posts and set-time posts (v0.15.0).** A photo, or a carousel of several, goes through the same life as a clip: add it, edit it (shape, a crop per photo, texts on the photos you pick, caption, hashtag groups), send it to the Queue with no score, and track it on the Calendar. YouTube Shorts is skipped because it takes video only, and a carousel longer than a platform allows sends its first photos there and says so. Any Queue item, photo or clip, can also go out at an exact day and minute, outside the regular schedule, without moving anything else.

| Add photos — pick or drop them, one carousel or a post per photo | The photo editor — crop each photo, put a text on photos 2–3, reorder, platform notes |
|---|---|
| ![Adding three photos as a carousel and stepping through them](docs/media/photo-import.gif) | ![Editing a carousel: crop, text on a range of photos, new cover](docs/media/photo-editor.gif) |
| **Post at a set time** — pick the day and minute, see when each platform goes out, then it's on the Calendar | **The dialog** — quick times, the time in your zone, one row per platform |
| ![Setting a time for a photo post and seeing it on the Calendar](docs/media/post-at.gif) | ![Post at a set time dialog](docs/media/post-at-dialog.jpg) |
| **A crop per photo** — the whole photo with the crop, thirds grid and zoom | **Instagram and 9:16** — said before the Queue, with the two fixes one click away |
| ![Cropping one photo of a carousel](docs/media/photo-editor-crop.jpg) | ![The 9:16 note for Instagram with its one-click fixes](docs/media/photo-editor-shape.jpg) |
| **Calendar** — set-time items show their own time with a clock mark beside the regular plan | **A clip at a set time** — YouTube stays out of its quiet hours, and the dialog says where it moves |
| ![Calendar week with photo posts at set times](docs/media/calendar-set-time.jpg) | ![YouTube moved out of the quiet window](docs/media/post-at-youtube.jpg) |
| **Photos in Edit** — a Photo or Carousel mark where clips show their kind, and no score | **Preview equals export** — the editor canvas (left) beside the posted JPEG (right) |
| ![Photo posts in the Edit list](docs/media/photos-in-edit.jpg) | ![Editor canvas beside the exported JPEG](docs/media/photo-preview-export.jpg) |

**Failed posts heal themselves (v0.16.0).** A post that fails goes back through the queue by itself until it's out: an hour later, six hours later, then the platform's next open slot each day, with freshly uploaded media and no limit on tries. YouTube's upload quota resets at midnight Pacific, so its retries go to the next YouTube slot after that. While it waits you see one calm *Retrying Thu 8:00 am* chip and nothing to do. Only what the app can't fix asks for you: a copyright or policy block, a file a platform won't take, or a channel whose Postiz sign-in broke, which is one *Reconnect* item per channel while its posts wait and then go out on their own. *Post now* on a Postiz platform now sends it through Postiz.

| Retrying is a quiet chip, never a red error | One item per channel that needs signing in again |
|---|---|
| ![Posts list and inspector with a retrying post](docs/media/self-healing.gif) | ![Reconnect Threads in Postiz, posts wait](docs/media/self-healing-signin.jpg) |

**Threads' "could not process the media" retries too (v0.31.2).** When Threads' own processing of a video fails, Postiz reports *"Threads could not process the media, please check the media format and try again"*, even for a file that posted fine on Threads before. That now retries by itself with freshly uploaded media like any other hiccup, instead of sitting in Problems; a real format reason, a duplicate or a policy block on Threads still stays with you.

| A Threads processing failure retries by itself: a calm chip, the error behind Details, no Problem | The same in dark |
|---|---|
| ![Threads failure retrying by itself](docs/media/threads-media-retrying.jpg) | ![Threads failure retrying by itself, dark](docs/media/threads-media-retrying-dark.jpg) |

**Photo with audio (v0.17.0).** Pick a photo and an audio file and DJ Queue makes a video of that photo, as long as the audio. The whole photo shows by default, in a 9:16 video over a blurred copy of itself, so a flyer or a square photo loses nothing; Fill the frame crops it like a clip instead. From then on it is a clip: the clip editor (trim, timed texts, cover, captions), the Queue with no score, the same loudness as every clip, and every platform a video posts to, YouTube Shorts included. Add audio from a photo post's editor or its ⋯ menu, or choose it in the import sheet and every photo becomes its own video. Change the audio or take it off again while nothing of it is scheduled; each step has Undo. The photo and the audio you picked are only read.

| Add audio — the photo's editor carries on as the clip editor; change the audio or take it off again | Photos with audio in one go — each photo becomes its own video |
|---|---|
| ![The editor as a photo post gets its audio: no audio yet, the video being made, the clip editor with the audio's name and length, then the audio changed and removed](docs/media/photo-audio.gif) | ![The import sheet with an audio file chosen for two photos](docs/media/photo-audio-import.jpg) |
| **Whole photo or Fill the frame** — one switch under the audio; Fill asks for the crop, Whole has nothing to fix, also after zooming in and Crop's Reset | **The post** — the whole photo over a blurred copy of itself, with a timed text |
| ![Switching between Whole photo and Fill the frame in the editor, then zooming the crop in and resetting it](docs/media/photo-audio-fit.gif) | ![A frame of the rendered post: the whole photo across the middle of a 9:16 video](docs/media/photo-audio-whole.jpg) |

**Text boxes keep the cursor (v0.17.1).** Click anywhere in a text box and type, or press Return in the middle of a line, and the cursor stays where you put it. Before, every edit in the middle of the Text on the video sent the cursor to the end, and a Return in an emptied box brought the Title back into it. One fix in the shared text box covers the Text, the caption, each platform's own caption, templates and notes, and a hidden check clicks, types and presses Return in each of them, watching the cursor, the box's height and its scroll every 8 ms.

| Return in the middle of a line, in the Text and the caption | The cursor stays right after the new line |
|---|---|
| ![Typing three lines in the Text box, clicking after "Afro" and pressing Return, then the same in the caption](docs/media/text-fields.gif) | ![The Text box split at the click, with the cursor at the start of the new line and the video showing the four lines](docs/media/text-fields-split.jpg) |

**32 texts and a countdown (v0.18.0).** A clip can now hold 32 timed texts (it was 12), enough for a quiz version with a header, three questions and a closing line. Any text after the first can be a **countdown**: pick Countdown 3 (or 5, or 10) and that one text shows 3, 2, 1, a second each, ending where the text ends, so a 3-2-1 takes one slot instead of three. Leave the text empty for just the number, or type `Next song in {n}` to put words around it. The export draws exactly what the editor shows, one number per frame. Agents use `djq overlay add <video> --countdown 3 --end 9`.

| Countdown 3 on one text: 3, 2, 1, then words around the number | 32 texts on one clip |
|---|---|
| ![Stepping through a countdown text in the editor: 3, then 2, then 1, then "Next in 1"](docs/media/countdown.gif) | ![The editor with all 32 text chips and the texts on the video](docs/media/thirty-two-texts.jpg) |

**Trim handles and timeline markers (v0.19.0).** The yellow trim handles sit inside the trim with a wide grab area, and a handle follows your pointer from where you pressed it, so it never jumps. Hold ⌥ while dragging for a tenth of the speed and no snapping; a pill shows the exact time as it moves. Click a handle and ← → move it by your arrow step (⇧ one frame); Esc lets it go. The timeline zooms with − and + (or = and -, or a pinch), Fit shows the whole file, and an overview bar under a zoomed timeline pans it. A file whose trim is a small part of it opens zoomed on the trim. Press M to drop a marker at the playhead (M on a marker removes it): trim handles, the playhead, text bars and platform cuts all snap to your markers, and they're saved with the clip.

| Grab, drag with the time pill, nudge with the arrows, M markers, snap, zoom | Markers in dark |
|---|---|
| ![Dragging the trim end with its time pill, nudging it, adding markers, snapping onto one and zooming](docs/media/trim-markers.gif) | ![The timeline with two markers in dark mode](docs/media/trim-markers-dark.jpg) |

**Click an empty spot to let go (v0.21.0).** A click anywhere empty in the editor (beside the picture, the timeline's blank space, the header, or the inspector's margins and headings) lets go of what was selected: the text loses its outline and highlighted bar, a clicked trim handle lets go so ← → move the playhead again, and a text box gives up the cursor so Space plays. Clicking something else just moves the selection there. Before, a clicked trim handle kept the arrow keys until Esc, which made the editor feel stuck.

| Select a text, click beside the picture; select the end handle, click the picture, → moves the playhead | Let go, in dark |
|---|---|
| ![Text 2 selected with its outline and bar, a click beside the picture clears both; the end handle selected, a click on the picture releases it and the arrow moves the playhead](docs/media/deselect.gif) | ![The editor in dark after a click on an empty spot: no outline, no handle selected](docs/media/deselect-dark.jpg) |

**The score box is a normal text box (v0.31.1).** On Score, the 0–100 box takes Backspace and Delete, ⌘A then Backspace empties it, and you can click or arrow the cursor through the number. ← / → still go to the previous / next clip while the box is empty, and ↩ save & next, ⇥ skip, ⌘⌫ exclude and esc (empty the box) work as before. Letters and spaces never get in (a pasted "72" with a line break is 72), and ⌘Z still undoes the last save or exclude. In Library, typing a score on selected clips now takes ⌫ for a digit before it saves.

| Type, ⌫, select all and empty, then ↩ saves the corrected 62 | 85 → ⌫ → 8, in dark |
|---|---|
| ![Typing in the score box, taking a digit back, selecting all and emptying it, then saving](docs/media/score-field.gif) | ![The score box after Backspace in dark mode](docs/media/score-field-dark.jpg) |

## Analytics

**v0.31.0.** The pipeline exists for posting consistently, so Analytics is about performance over time. Six metric tabs
(Views, Likes, Engagement, Followers, Posts, Views per post) each show the change from the period before and pick what
the main chart shows; then consistency (streaks, days on target and a year grid of posting days), posts per week above
views per week, how posts grow day by day, first posts against reposts, versions and weekdays, top clips, and each
platform's own account numbers. Library sorts by Most views, cards carry their views, and a post's numbers over time
sit in the Posts inspector. `djq analytics` prints the same as text or JSON.

| Click a tab, pick a period or a platform, open a top clip | The whole board (sample data) |
|---|---|
| ![Clicking through Analytics](docs/media/analytics.gif) | ![Every Analytics card](docs/media/analytics-board.jpg) |
| **One platform: every post's curve behind the median** | **Library › Most views, with views on each card** |
| ![TikTok posts and their median](docs/media/analytics-tiktok.jpg) | ![Library sorted by views](docs/media/analytics-library.jpg) |
| **A post's views over time, in the Posts inspector** | **Analytics in dark mode** |
| ![Posts inspector with the views chart](docs/media/analytics-post.jpg) | ![Analytics, dark](docs/media/analytics-dark.jpg) |

Postiz only gives most numbers "as of now", so DJ Queue keeps a dated snapshot each time it asks (each post at 12 hours,
1, 3, 7, 14, 30, 60, 90, 180 and 365 days; each account once a day). That's where the history comes from. Analytics use
at most 8 Postiz calls an hour from spare budget and wait while anything is being posted. What each platform gives
through Postiz, checked on my channels:

| Platform | Per post | Account, per day | Account, totals only | Followers |
|---|---|---|---|---|
| TikTok | Views, Likes, Comments, Shares | – | Views, Likes, Comments, Shares (kept daily) | – |
| Instagram | Views, Reach, Likes, Comments, Shares, Saves | Reach | Views, Likes, Comments, Shares, Saves, Replies | – |
| Facebook | Plays, Reactions, Engagement | Impressions, Media views, Engagement, New followers | – | per day |
| YouTube Shorts | Views, Likes, Comments, Favorites | Minutes watched, Avg view duration and %, Likes, Subscribers gained/lost | – | per day |
| Threads | Views, Likes, Replies, Reposts, Quotes | Views | Likes, Replies, Reposts, Quotes | – |
| X | – | – | – | – |

Plus DJ Queue's own records for every platform: when each post went out, version, repost number, score and missed
slots. Details: [`docs/analytics.md`](docs/analytics.md).

## What it does

The app follows a clip's life — **Score → Edit → Queue → Calendar** — with one job and one primary action per screen, on a calm, rounded design system modelled on ChatGPT's look and shadcn/ui component anatomy.

- **Intake** — watches my session folders; every clip exported from my CapCut markers shows up automatically. Renamed files are re-found by content fingerprint; deleted files are flagged, never lost.
- **Score & queue** — I score each clip 0–100 on a large autoplaying preview; the queue orders the backlog worst → best (to warm up new accounts) or best → worst. Every list has Cards / Grid / Single / List views and one shared header (search, view modes, page chips, one Filters popover with removable chips, sort; remembered per page, ⌘F to search). Lists show each clip as it will post: small background-generated proxies carry the crop and trim, the text overlay is drawn live during its window, and covers include the text. Small previews show their cover and play only under the pointer; large ones play by themselves.
- **Search everything** — ⌘K finds clips (by caption, overlay text, hashtags, notes and file name too), posts, weeks ("12 nov"), sessions, every setting and every action from anywhere in the app, literally and without guessing. ⌘F stays a filter for the list on screen.
- **Keyboard-first editor** — Space plays or pauses even right after typing (a click on the picture or Esc lets go of the field), ← / → jump by a step you choose (2 s by default, ⇧ for one frame) with a try-it strip in Settings, and ↑ / ↓ move to the previous or next clip.
- **Photo posts** — add one photo or a carousel (JPEG, PNG, HEIC, WebP, TIFF; the app keeps its own copy and never touches the original). The same editor opens in a photo mode: a shape for the post (4:5 by default), a crop per photo, the same texts and looks shown on the photos you choose, captions, templates and hashtag groups, with the canvas drawn by the code that makes the posted JPEGs. Photos need no score.
- **Photo with audio** — one photo plus an audio file (MP3, M4A, WAV, AIFF, FLAC, or the sound of a video; up to 20 minutes) becomes a real video file in a few seconds: the whole photo in a 9:16 frame over a blurred copy of itself, or filling the frame with your own crop. It then behaves as a clip everywhere, marked "Photo + audio", needs no score, and asks for a title before it goes to YouTube. `djq photo add <photo> --audio <file>` does the same from the command line.
- **Post at a set time** — an exact day and minute for any Queue item, on every platform at once, outside the posts-per-day plan. It never takes a regular place, nothing else moves for it, and the scheduler never shifts it.
- **Vertical editor** — crop a 4K 16:9 frame to 9:16, trim starting on my original markers (with grace to extend), overlay text (up to 32 timed texts like CapCut, each with its own start, end, font and colours, tucked behind a collapsed Advanced row, and a countdown text that shows 3, 2, 1 in one slot), captions with per-platform limits, a cover frame, versions for reposts (each with its own *Posts*: once, twice, never), multi-platform safe zones and realistic phone previews of each platform's UI with the real caption and handle.
- **No intelligence in the app, by design** — the app is a UI over scripts. Song names and titles come from metadata my agents write (`title_suggestions` in the manifest) and show up as chips; when a name is ambiguous, *Ask an agent* copies a ready-made prompt. Outside agents read and change everything through the `djq` CLI (JSON in/out), documented as a Claude skill.
- **Stage = readiness** — there are no Ready / Needs edit labels: a clip in Edit isn't ready, the Queue only ever holds ready clips, and a queued clip that becomes invalid (crop cleared, a platform limit changed, file missing) moves back to Edit by itself with a chip saying why. Any clip can move one stage back or forward from wherever it is (e.g. *Back to Edit* from the Queue; a scheduled clip can go back to the Queue), with the reason shown when a move isn't allowed (nothing already posted is ever pulled back) and one-step undo.
- **Every control explains itself** — every icon-only button and badge has a tooltip (label, shortcut, and why it's disabled), enforced by a lint in the test suite; every data-changing click has Undo or asks first, and ⌘Z always undoes the most recent action (a whole editor session counts as one).
- **Defaults + bulk editing** — new-clip defaults for frame, trim, text, cover, captions and platforms (clips store only overrides, so changing a default updates every untouched clip); bulk actions with a confirmation sheet showing exactly what changes and one-step undo, a Caption dialog that sets a template and several hashtag groups on many clips with a live preview, and a Crop dialog that moves many clips at once and checks them one by one.
- **Queue is the last step** — only my Send to Queue moves a clip out of Edit, and being in the Queue is my approval: the engine gives every post in the Queue a day (every version, every repost), new clips within about a week, and I can drag, swap, pin or unschedule anything before it goes.
- **Calendar** — Day, 3 Day, Week and Month views of the videos going out and where each one posts, with a filter per platform.
- **Background engine** — runs at login, renders scheduled posts ahead of time (1080×1920 H.264, loudness-normalised to −14 LUFS), and notifies me when each platform post is due.
- **Manual publisher (phase 1)** — the Calendar's Day view: drag the file into the upload page, copy the platform-specific caption, mark posted with the URL. Built behind a `Publisher` interface.
- **Postiz publisher (phase 2, v0.7.0)** — per platform, Manual or Postiz. Once a clip is scheduled and a render exists, the engine uploads it and schedules it in Postiz at the slot, so posts go out with the Mac off; edits, re-renders and plan changes replace or cancel the Postiz post, and the engine syncs back the state, the live link, failures and copyright blocks. A one-switch Test run (TikTok inbox, YouTube unlisted, Postiz drafts for the rest), a request budget, and a fallback to the Calendar for any platform Postiz can't take. Contract: [`docs/postiz.md`](docs/postiz.md); first-run checklist: [`docs/postiz-test.md`](docs/postiz-test.md).
- **Failure handling** — missed slots shift that platform's plan without ever double-posting. A post that fails retries by itself until it goes out (+1 h, +6 h, then the platform's next slot every day; YouTube's quota on its next slot after midnight Pacific), with fresh media and the retry already in Postiz so it goes out with the Mac off; it shows one calm "Retrying Thu 8:00 am" chip and nothing to audit. A channel whose Postiz sign-in broke is one "Reconnect TikTok in Postiz" item while its posts wait and then go out by themselves. Only copyright blocks and failures a retry can't fix ask for you.
- **Analytics** — performance over time from dated snapshots of what Postiz reports, consistency (streaks, days on target), how posts grow, reposts against first posts, top clips and each account's own numbers; see [Analytics](#analytics).
- **Doctor** — `djq doctor` checks everything (manifests, missing files, renders, overdue posts, runway, DB integrity, disk, tools) and prints a report an AI agent can act on, paired with a skill that documents the safe fix for every finding.

## Screens

| Score | Edit |
|---|---|
| ![Score](docs/media/score.jpg) | ![Edit](docs/media/edit.jpg) |
| **Editor — timed texts on the timeline** | **Editor — safe zones per platform** |
| ![Editor with three timed texts](docs/media/editor.jpg) | ![Editor safe zones](docs/media/editor-zones.jpg) |
| **Editor — platform previews side by side** | **Captions on many clips** |
| ![Editor platform previews](docs/media/editor-preview.jpg) | ![Bulk caption dialog](docs/media/bulk-caption.jpg) |
| **Calendar: Week** | **Calendar: Month** |
| ![Calendar, Week view](docs/media/calendar-week.jpg) | ![Calendar, Month view](docs/media/calendar-month.jpg) |
| **Calendar: Day** | **⌘K search** |
| ![Calendar, Day view](docs/media/calendar-day.jpg) | ![Command palette](docs/media/search.jpg) |
| **Posts — one card per clip and day** | **Library** |
| ![Posts](docs/media/posts.jpg) | ![Library](docs/media/library.jpg) |
| **Settings — new clip defaults** | **Settings — captions and hashtag groups** |
| ![Settings, new clip defaults](docs/media/settings-defaults.jpg) | ![Settings, captions](docs/media/settings-captions.jpg) |
| **Analytics** | **Analytics in dark mode** |
| ![Analytics](docs/media/analytics.jpg) | ![Analytics, dark](docs/media/analytics-dark.jpg) |
| **Queue in dark mode** | **Edit — cards** |
| ![Queue, dark](docs/media/queue-dark.jpg) | ![Edit cards](docs/media/edit-cards.jpg) |

*Screens and clips are captured off screen from a scratch copy of my clips, with sample titles mixed in; nothing in them posts. `scripts/live-checks.sh` captures them and `scripts/readme-media.sh` turns the captures into these files.*

## Architecture

```mermaid
flowchart LR
  subgraph Disk["~/Movies/DJ Video (read-only sources)"]
    VJ[videos.json manifests] --> CL[4K clips]
  end
  subgraph App["DJ Queue.app (launched at login)"]
    UI[SwiftUI window + menu bar]
    ENG[Engine loop<br/>every 60 s / on wake]
  end
  CLI[djq CLI]
  DB[(SQLite<br/>single source of truth)]
  R[Renderer<br/>Core Text overlay + ffmpeg]
  P[Publisher protocol<br/>Manual · Postiz]
  VJ -- intake --> ENG
  UI <--> DB
  CLI <--> DB
  ENG <--> DB
  ENG --> R --> OUT[Ready to Post/Shortform]
  ENG --> P --> N[Notifications · Calendar · Postiz]
```

- **One process, three roles.** A LaunchAgent starts the app in agent mode at login; the same process hosts the engine loop, the menu-bar item and (on demand) the main window. macOS only delivers notifications from an app bundle, which drove this design. A file lock guarantees one engine per database; the CLI shares the same WAL-mode SQLite file.
- **Core library (`DJQCore`)** holds everything testable: models, store, intake, validation, captions, planner, engine, renderer, Doctor. The app and the CLI are thin shells over it.
- **Data model.** Videos (identity from the manifest; app-owned fields like score are never overwritten by intake), edits, text versions (each one its own copy since v0.20.0), weekly plans, and platform posts with an append-only history. A fix or repost creates a new attempt; history is never rewritten.

## Engineering highlights

- **Preview equals export.** Overlay text (including colour emoji) is rendered once with Core Text into a transparent PNG; the editor draws that exact image over the player and ffmpeg composites the same image into the final video. Measured difference between the editor preview and a frame grabbed from the rendered MP4: ~1.5/255 (codec noise). Timed texts are checked the same way at several points in the clip (the GIF above).

  ![Preview vs export](docs/media/preview-vs-export.jpg)
  *Editor preview (left), frame from the exported MP4 (middle), difference ×8 (right).*

- **Loudness.** Two-pass EBU R128 normalisation so a phone-mic clip and a clean desk-feed clip play at the same volume (−11.2 and −13.2 LUFS sources → −14.1 LUFS both, true peak ≤ −1 dBTP).
- **Never double-post.** Every planner operation (auto-schedule, swap, move, push, skip, reset, missed-day shifts) goes through one placement rule; an invariant check runs after every operation in the tests, and a reviewer fuzzed 80 × 60 random operations with zero violations.
- **Time is hard.** Slots are scheduled in America/New_York; a reviewer-found bug where every slot was an hour off on the DST change day is covered by a test.
- **Crash-safe background work.** Kernel `flock` per render plus atomic status claims, so the app and the CLI can't render the same file; ffmpeg timeouts; failed renders back off instead of starving the queue.
- **Never touch source footage.** The app writes only to its own output folders; enforced in review and checked in the final acceptance run.
- **Checked in the real app, off screen.** Every build runs click-through checks against the real app (clicks, typing, scrubbing, hovers) with its windows parked off every display, players muted and a guard that fails the run if anything reaches the screen or takes focus. The GIFs above are those runs.

## How it was built

I wrote the product spec, then directed AI coding agents (Claude Code) through a structured process I use for larger builds:

1. **Design before code** — an inventory of every screen, control and state (~110 slots), a locked visual reference per slot, and one decision page with 28 product/design questions and pictures (text styles rendered on real frames from my footage). I answered once; the answers became binding (`DECISIONS.md`).
2. **Contracts, then parallel work** — a foundation layer and an API contract (`ARCHITECTURE.md`), then four agents building in parallel on separate branches with disjoint file ownership: renderer, engine + CLI + Doctor, main UI, editor.
3. **Independent review on every branch** — a fresh reviewer agent per milestone checked spec fidelity and code quality, with probes. Real bugs caught this way: a double-post path after a missed day, an edit hash that would have re-rendered and overwritten files whenever a platform was toggled, a DST off-by-an-hour, trim handles that stuck, crop maths 1 px off the export.
4. **Integration and a final end-to-end review** against the spec's acceptance criteria on my real clips, with screenshots of every screen beside its reference, then ship.
5. **Round 2 — redesign from my own usage notes.** After scoring my first set I staged 14 changes (too "rectangly", no bulk editing, unclear controls, the app guessing names). They were turned into a new design lock (`design/DESIGN-v2.md`), a SwiftUI design system (`design/DESIGN-SYSTEM.md`), a core rework (defaults with override semantics, bulk ops with an undo journal, proxies, an agent API) and rebuilt screens — again in parallel branches with independent reviews, a lossless schema migration verified against my real data, and a final end-to-end review. Decisions are logged in `DECISIONS-R2.md` and `design/*-DECISIONS*.md`.
6. **Round 3 onward — fixes from daily use**, same process, one decision log per round (`DECISIONS-R<N>.md`): stage moves, grouped post cards, tooltips and undo everywhere, auto-update, Postiz, retries, ⌘K search, the Calendar, timed texts, and off-screen live checks. Every fix is committed, pushed and shown in this README.

The commit history shows that flow (`Co-Authored-By` lines mark agent-written commits). Design artifacts are in `design/` (`INVENTORY.md`, `DESIGN.md`, `REFS.md`, text-style mockups) and the decision page is `DECISIONS.html` (its third-party reference images aren't published).

## Run it

Requires macOS 15+, a Swift 6 toolchain (Xcode or Command Line Tools) and `ffmpeg` (`brew install ffmpeg`).

```bash
swift build && swift test                  # the full suite
scripts/build-app.sh                       # builds "build/DJ Queue.app" with the djq CLI inside
scripts/build-app.sh --install             # copies to ~/Applications and links ~/bin/djq (keeps the replaced build)
```

**Auto-update (v0.6.0+).** Once installed, every commit to `main` installs itself. A LaunchAgent watches the branch; the
runner builds and tests the commit in a scratch checkout (never the working tree or the real database), backs up the
database, installs, restarts the engine and checks that every clip's id, score and title survived and Doctor found no
new errors. A failed check rolls back to the previous build. Docs-only commits are skipped. With the window open it
waits as **Update ready** (What's new · Restart & update · Later); failing tests show **Update blocked**.

```bash
djq autoupdate status                      # on/off, installed build, main, ready/blocked, last result
djq autoupdate on | off                    # load / unload the watcher
djq autoupdate run                         # check main now (the same path a commit takes)
djq autoupdate rollback [--restore-db]     # back to the kept previous build
djq autoupdate log [--run]                 # the log, or the last run's build and test output
```

The app reads session folders at `~/Movies/DJ Video/Sessions/<date – name>/videos.json` (written by my CapCut export scripts). To run against a scratch copy instead of real data, set `DJQ_ROOT` (the "DJ Video" folder) and `DJQ_HOME` (database and logs) and launch the binary inside the bundle directly. `scripts/live-checks.sh <dir>` renders every screen in light and dark and runs the click-through checks, all off screen; `scripts/readme-media.sh <dir>` turns that run into the README's stills and GIFs in `docs/media/`.

## Layout

```
Sources/DJQCore/        core library — models, store, intake, captions, validation
  Render/               Core Text overlay, media helpers, ffmpeg renderer
  Engine/               queue, planner, scheduling, post actions, engine loop, Doctor
Sources/djq/            CLI
Sources/DJQueueApp/     SwiftUI app — queue, calendar, library, posts, health, settings, editor, menu bar, ⌘K search
  Snapshot/             off-screen captures, click-through scripts and the screen guard behind scripts/live-checks.sh
Tests/DJQCoreTests/     Swift Testing suite
Sources/DJQueueApp/DesignSystem/  tokens + components (shadcn-style anatomy in SwiftUI)
skills/                 Claude skills: Doctor report, agent access via djq, djq-daddy build process (plan → review → ship)
scripts/                build, tests, live checks, README media, title-suggestion formatter
docs/media/             README stills and GIFs
design/                 inventory, design specs v1/v2, design system, decision logs
```

## Status

In daily use (v0.12.1). Phase 1 (manual publishing) shipped first, then the round-2 redesign and fixes from daily use: tooltips and undo everywhere, stage = readiness, auto-update on every commit to `main` (v0.6), the Postiz publisher (v0.7), own hashtag groups and caption templates (v0.8), automatic retries (v0.9), ⌘K search (v0.10), Queue as the last step with a Day / 3 Day / Week / Month Calendar (v0.11), timed texts with their own look (v0.12) and live checks that run entirely off screen (v0.12.1). Next: analytics-driven, opt-in reposting of underperforming posts and a one-way Notion sync of posts.

## License

MIT — see [LICENSE](LICENSE).
