# Global Copilot Instructions

## Writing style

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

## Commit messages

Write commits as a sequence of small, incremental commits, each doing one thing.

**Subject line**
- Succinct, imperative, sentence case, no trailing period (e.g. "Load rails_helper in connectivity specs").
- Describe the change, not the file or process. Keep it well under ~70 characters.
- Start the subject with the ticket key and a colon, for example `API-60568: Load rails_helper in connectivity specs`.
- Take the subject line key from the following:
  1. Ticket number, if one is known (e.g. `DS-39: `)
  1. Work type and, optionally, target (e.g. `chore: `, `fix(org): `, `feat(emacs): `, etc)
- Put the ticket key only in the subject. Do not repeat it in the body or trailers, and do not add a hyperlink to it. Commit messages are plain text.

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
- Never push unless asked.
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

## Shell tools

This machine uses GNU tools by default, not BSD tools. Unprefixed commands such as `sed`, `grep`, `awk`, `find`, `xargs`, `date`, `stat`, `tar`, and `cp` are the GNU versions.

- Write GNU syntax and flags (for example `sed -i` with no suffix argument, `grep -P`, `date -d`, `stat -c`, `find -printf`).
- Do not write BSD workarounds (for example `sed -i ''`, `date -v`, `stat -f`).
- Use `g`-prefixed names (`gsed`, `gdate`) only if an unprefixed command fails because it is not GNU.
