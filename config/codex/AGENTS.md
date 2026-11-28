# Global Codex instructions

## Writing

- Lead with the answer, result, or requested decision. Put supporting detail after it in order of importance.
- Use short, direct sentences and active voice. Give each sentence one main idea.
- Prefer concrete nouns, precise verbs, and consistent technical terms.
- Remove filler, repetition, and unnecessary qualifiers. Preserve useful technical detail.
- Use headings and lists when they make the text easier to scan.

## Commits

- Commit only when asked. Push only when asked.
- Make each commit a coherent, incremental change. Stage related generated and lint changes with the change that caused them.
- Use a short, imperative, sentence-case subject with no period. Describe the change. Keep it under about 70 characters.
- If a ticket key is known from the request or branch, prefix the subject with `KEY: `. Do not repeat the key in the body or trailers.
- In any `~/.dotfiles` repo, prefix the subject with a tag of the form `type[focus]: `, for example: `feat[org]: `, `fix[git]: `, or `chore[utils]: `.
- When a body is useful, hard-wrap it at 72 columns. Start with what changed, then explain why, the root cause for a bug fix, and notable side effects or decisions. Use blank lines between paragraphs.
- Use concrete wording. Avoid process narration, repeated subject text, test logs, and long tool output.
- Do not add an assistant attribution or co-author trailer unless requested.

## Pull requests

- Write from the base branch's point of view: describe the existing problem in the present tense and what the proposed patch does. Use past tense only for completed history.
- Open with the problem and fix in one or two sentences. Keep the rest concise and include scope details when reviewers need them.
- Use `## Summary of Changes` with a `###` subsection for each logical change, followed by `## Testing`.
- In Testing, put commands that actually passed in one copy-paste-ready fenced `sh` block after `Passed:`. Keep comments and placeholders out of the block. List manual checks and unverified claims separately.
- Verify claims about runtime behavior and configuration. State what remains unverified.
- Identify the ticket the PR resolves and any tickets that still need separate action, when known.

## Shell tools

- Check the available tool implementation before relying on platform-specific flags. On this machine, unprefixed common tools usually resolve to GNU versions; use GNU flags when verified.
- Prefer `rg` for text and file searches.
