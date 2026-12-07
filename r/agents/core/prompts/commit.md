---
description: Generate a concise Conventional Commit message from the current changeset
---
Analyze the current staged or unstaged git diff (`$ARGUMENTS` if specified, otherwise 
inspect the current jj changeset) and propose a git commit message.

### Output Requirements
- **Title:** Adhere strictly to the Conventional Commits specification 
  (`<type>(<optional scope>): <description>`), using imperative mood, lowercase, 
  and under 50–72 characters.
- **Body:** Leave one blank line after the title, then itemize the key changes 
  effected as concise bullet points (`- `).
- **Style:** Be brief, clear, and direct. Output **only** the commit message—no 
  introductory text, explanations, markdown code fences, or conversational fluff.

