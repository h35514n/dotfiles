# Global Codex instructions

## Writing

In chat and in documentation, follow the principles of ASD-STE100 Simplified
Technical English:
- Use short, direct sentences and active voice.
- Express one main idea per sentence.
- Prefer concrete nouns and precise verbs.
- Use consistent technical terminology.
- Eliminate filler, repetition, and unnecessary qualifiers.
- Lead with results, not explanations of your process.
- Organize text bottom line up front (BLUF). Put the conclusion, answer, or
  requested decision in the first sentence. Put supporting detail after it,
  in order of importance. This applies to chat replies, documentation, and
  each section or paragraph.
- Preserve technical detail; reduce verbosity, not substance.
- Use headings and lists only when they improve comprehension.

## Issue branches

- Name each new issue branch with the lowercase issue key alone, for
  example `ds-185`. Keep the short descriptive title in Git's local
  branch description.
- Set the title with `git describe-branch -b ds-185 "Define the work item experience"`.
  Verify it with `git describe-branch -b ds-185`. Use the actual branch
  name and title. Preserve an existing accurate description.
- Keep integration branches and unrelated branches intact.

## Commit messages

Commit incrementally during implementation without asking. Keep each
commit focused on one change and independently correct.

**Subject line**

- Start with a lowercase work type, a colon, and a space. Omit brackets.
  For example, use `feat: Define the work item experience`.
  Common work types include `feat`, `fix`, `refactor`, `test`, `docs`, and `chore`.
- Describe the change in sentence case. Keep the subject under 70
  characters and omit the trailing period.
- In any `~/.dotfiles` repo, prefix the subject with a tag of the form
  `type[focus]: `, for example: `feat[org]: `, `fix[git]: `, or `chore[utils]: `.

**Body (1-3 short paragraphs, hard-wrapped at 72 columns)**
- Apply BLUF. Make the first paragraph a one- or two-sentence statement of what the change does, in plain terms. Put the reason, root cause, and side effects in the paragraphs after it.
- Insert real line breaks so no body line exceeds 72 columns. Do not write a paragraph as one long line. Put a blank line between paragraphs.
- Explain *why* and the effect after the opening paragraph: the problem or constraint, then what the change does about it.
- Name the root cause when fixing a bug, in plain terms ("X boots Rails in development before Y sets RAILS_ENV=test"), not just the symptom.
- Mention notable side effects or non-obvious decisions (e.g. "Gemfile.lock also bumps X as required by the new gems").
- Wrap code identifiers, constants, and settings in backticks (`DocumentTrace`, `received_from`).
- Use a short hyphenated list only for enumerating discrete items (gems added, components included). Lead with a sentence, then list. Otherwise write prose.
- Prefer concrete wording over narration of effort. No filler, no "this commit/this PR" restatement of the subject, no test-run logs.
- Don't paste long tool output (advisory dumps, stack traces) unless the commit is specifically about that output.

**Process**
- When the issue, branch, or user request identifies a ticket, append
  its uppercase key as a final trailer, for example `Ticket: DS-185`.
  Separate it from the body with a blank line. Keep the key out of the
  subject. Omit the trailer when no ticket applies.
- Commit only changes that belong to the requested work. Leave unrelated
  changes intact. Never push without explicit user authorization.
- Stage by logical group so each commit builds and passes on its own; keep lint-only or generated changes with the change that caused them.

## Pull request descriptions

A PR description proposes a change against the base branch. The change has not landed, so write from that point of view. (Commit messages are different. They record history, so the past tense is correct there.)

- Describe the problem on the base branch in the present tense: "`X` currently does Y", "the job cannot find Z". Do not write "X did Y". Past tense implies the bug is already fixed.
- Describe the change as what this patch does: "This patch updates `X` to ...", "This change adds ...". Do not write "X now does ..." or "X was changed".
- Use the past tense only for history that is truly finished, such as an earlier PR or an incident.
- Do not state facts about runtime behavior (flag state, environment values, which Rails mode runs where) unless you verified them. Say what you did not verify.
- Keep it short. Open with the problem and the fix in one or two sentences. Omit root-cause detail, acceptance-criteria references, and "this PR does not do X" paragraphs. Add a scope note only when a reviewer could misread what the PR changes.
- Structure: a `## Summary of Changes` heading with one `###` subsection per logical change, then a `## Testing` heading last.
- Put enumerated items (flags, files, settings) in a bullet list, one per line. Keep prose for explanation.
- In Testing, write "Passed:" followed by one fenced `sh` block of the commands that passed. Do not list example counts. Then use short bullets for manual checks and for anything not verified.
- Keep Testing code blocks copy-paste ready. Put no comments in the block, because reviewers may copy it into a terminal. Describe each command's expected result in a bullet below the block. Use real arguments, not placeholders. Use a loop for repeated commands (for example, `for env in dev qa sandbox prod; do ...; done`). Put every command that backs a claim in the block. If a claim has no command, list it under "Not verified".
- Say which ticket this PR resolves and which tickets still need other action, such as runtime config changes.

## Pull request images

To attach images to a PR, use `gh pr edit` with one `--attach` flag per image.

```bash
gh pr edit 43 \
  --attach tmp/screenshots/standup-light.png \
  --attach tmp/screenshots/standup-dark.png
```

## Shell tools

- Check the available tool implementation before relying on platform-specific flags. On this machine, unprefixed common tools usually resolve to GNU versions; use GNU flags when verified.
- Prefer `rg` for text and file searches.
