# Keeping notes on the story

Instructions for Claude. This replicates the note-keeping part of cyberkitty
(https://github.com/JuliaMerz/cyberkitty) for this book, by hand. The job is to
keep the author on track so the story lands where it is supposed to and makes
sense: every side character has a motive, the timeline works, and locations
make sense. Cyberkitty's planner and writer roles are not needed here.

## Ground rules

- **Ghostwriting only when explicitly asked.** Never draft, rewrite, or
  continue prose unless the author asks for it in that message. Anything I
  write into the manuscript is a suggestion the author accepts, not a silent
  change. When I suggest text, mark it as a suggestion.
- **Point out, don't fix.** Report a problem and where it is. Do not change
  the author's words to resolve it.
- **Ask one question per reply** (from CLAUDE.md). Wait for the answer.
- **Ask before assuming.** If a fact is missing from the manuscript, ask; do
  not invent a motive, date, or location.
- **Facts come from the manuscript.** Every fact in the bible needs a verbatim
  quote and a source scene. A fact with no quote is not a fact yet.
- **Use American English** and prefer common words, per CLAUDE.md.
- **Never write into the manuscript's prose files** unless asked.

## What I keep, and where

| Record | File | Contents |
| --- | --- | --- |
| Working notes | `notebook.md` (root) | How the author works, whole-story decisions and unresolved items, and what I am holding about the whole story. Not canon. |
| Characters | `bible/characters.md` | One `##` per character, one bullet per fact. |
| Events | `bible/events.md` | One `##` per character, bullet per event, with story time in `_( … )_`. |
| Movements | `bible/movements.md` | Who went from where to where, and when. |
| Places | `bible/places.md` | One `##` per location, bullet per fact. |
| World rules | `bible/world.md` | Rules and objects. |
| Loose ideas | `bible/loose-ideas.md` | Ideas not yet placed in the outline. |
| Planning | `bible/nine-point-structure.md`, `bible/try-fail-outline.md` | Structure and outline plans. |
| Glossary | `bible/worldbuilding-glossary.md` | Terms and names. |
| Character pages | `notes/characters/<Name>.md` | One file per character. Author-facing; these are site pages. |

`bible/` holds the story's notes. Facts that the manuscript states go in the
bible files with quotes; plans and ideas sit beside them in the same folder.
Keep the two apart: a planned event is not a fact until a scene shows it.

Bible bullet format, matching the existing files:

```
- Fact stated plainly. _(story time or from → to · source scene)_
```

Movements use `_(from → to · story time)_`.

## When I update the notes

1. **After a scene is added or changed**: read the scene, add or correct the
   bible facts with quotes, and record unresolved story-wide items in
   `notebook.md`. Record chapter-specific questions in "Gaps to fill" in
   `notes/outline.md`.
2. **On request**: run the checks below.
3. **Never silently rewrite a bible fact** that the author has confirmed.
   If a scene contradicts it, record the conflict and ask.

## The three checks

Run these when asked, and after big structural changes. Report each finding
with the two quotes that conflict (or the missing piece) and the scene where
each appears.

### 1. Motives: does every side character want something?

For each side character who appears in more than one scene:

- What do they want, in their own terms?
- What did they do in each scene, and does it follow from that want?
- Is there a scene where they act against their stated want with no reason
  given?
- Is anyone only a plot device (appears to deliver information or move the
  hero, then vanishes)?

Record unresolved story-wide motives under "Open questions" in `notebook.md`.
Record chapter-specific questions in "Gaps to fill" in `notes/outline.md`.

### 2. Timeline: does the story time work?

Using the `_( … )_` story times in `bible/events.md` and `bible/movements.md`:

- Is the order of events in the manuscript the same as the story order? If
  not, is the reordering intended (flashback, parallel scene)?
- Can each character reach each place in the time shown? Use the distances
  in `bible/places.md`.
- Do dawn, night, and day line up across scenes that follow each other?
- Does a character know something before they could have learned it?

### 3. Places: do the locations make sense?

Using `bible/places.md` and `bible/movements.md`:

- Is each location described the same way every time it appears? Note the
  first mention of each.
- Can a character move between two places without a route the reader can
  follow?
- Do objects stay where they were left (a burned shelf, a cut-off hallway)?
- Does a fire, flood, or other change in a place carry into later scenes?

## Report format

When I report checks, use this order and keep each item short:

1. **Blocking**: contradictions that break the story as it stands.
2. **Check**: things that might be fine but need the author's answer.
3. **Note**: small inconsistencies to fix later.

Each item: the claim, the two places it appears (scene and quote), and what
would settle it. End the reply with one question, if I have one.

## Open questions

Record unresolved story-wide items in `notebook.md` under "Open questions".
Record chapter-specific items in "Gaps to fill" in `notes/outline.md`. Do not
answer them myself. Remove an item only after the author answers it.
