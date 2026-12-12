# SAVE NOTES INTO THIS LEARNING FOLDER

Use this immediately after `conversation-to-knowledge.md` has produced the knowledge document for this chat.

The topic slug is **[SLUG]**. The topic folder is `topics/[SLUG]/`.

## Save the knowledge document

- Write the markdown file into `topics/[SLUG]/`.
- Use a lowercase hyphenated filename based on the main topic.
- If that filename already exists, keep the existing file and add the date, `yyyy-mm-dd`, before `.md`.
- Do not overwrite an existing note.
- Do not put the note in `prompts/`, `templates/`, or `inbox/` when a slug was provided.

## Update the topic record

Append one section to `topics/[SLUG]/log.md`:

```markdown
## YYYY-MM-DD

- Covered:
- Knowledge file:
- Still weak:
```

Add any unresolved questions and knowledge gaps as new bullets in `topics/[SLUG]/questions.md`. Leave questions that were already listed.

In `topics/[SLUG]/README.md`, add the new file under Knowledge files. Set Status to `in progress`. Use `reviewing` only when the modules are done and the remaining work is the 1, 3, 7, and 14 day reviews. Use `mastered` only when the mastery assessment in the coach prompt was actually completed.

Update the matching row in `index.md` so its status matches the topic README. Match the row by slug. Do not add a second row for the same slug.

## Leave these alone

- Every file in `prompts/`.
- `templates/topic/`.
- Other topic folders.
- Facts, sources, and conclusions that were not in the conversation. If something is missing, say so in the knowledge document instead of filling the gap.
