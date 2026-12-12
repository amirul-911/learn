# Learn

A place to study any subject, then keep the results as markdown.

The prompts in `prompts/` run the lesson. The folders in `topics/` store what you learned. A prompt file is never a note, and a note is never edited into a prompt.

## Start a subject

In PowerShell, from this folder:

```powershell
.\scripts\new-topic.ps1 "Hash maps"
```

That creates `topics/hash-maps/` from `templates/topic/` and adds one row to `index.md`. If that folder already exists, the script stops and leaves your notes alone.

## Run a session

1. Open `prompts/master-any-topic-eng.md` or `prompts/master-any-topic-malay.md`.
2. Replace `[TOPIC]` or `[TOPIK]` with the subject title.
3. Paste it into a new chat. The coach asks one question at a time. Answer before it moves on.
4. When the session is worth keeping, paste `prompts/conversation-to-knowledge.md`.
5. Then paste `prompts/save-notes.md` with the topic slug filled in, so the note lands in `topics/<slug>/` and the log and index stay current.

Loose files that do not belong to a subject yet go in `inbox/`. Leave them there until you attach them to a topic.

## Status values

Use these in `index.md` and in the topic `README.md`:

| Status | Meaning |
| --- | --- |
| not started | Folder exists, no session yet |
| in progress | At least one session is underway |
| reviewing | Modules are done and you are on the 1, 3, 7, and 14 day reviews |
| mastered | The mastery assessment was completed and the gaps are recorded |

Set `mastered` only after that assessment. Being able to restate a definition is not mastery.

## Layout

```
prompts/          reusable coaches and the export instructions
templates/topic/  copied once per subject
topics/<slug>/    notes for one subject
inbox/            files not tied to a subject yet
index.md          one row per subject
scripts/          new-topic.ps1 and its tests
```
