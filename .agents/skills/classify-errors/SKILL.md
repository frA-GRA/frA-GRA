---
name: classify-errors
description: Use this skill to obtain the current list of errors and warnings for a rust workspace. If requested to get a list of errors or if it is necessary for another task, follow the directions in this skill.
user-invocable: true
---
# Classify Errors and Warnings

Always use MCP tools when an appropriate one is available. Never call "rustc" or "cargo" in a shell unless there is not rust MCP server.

When asked to classify errors, classify warnings, show errors, show warnings, or otherwise determine the current compilation state of a rust workspace always use "clippy" to assess compilation errors and warnings.

## How to classify

Errors and warnings shall be placed in "error classes". "Error classes" represent identical or similar errors at different code locations. Similarity is based on general classification (such as borrow checking), similar causes (such as API changes in a dependency), and similar fixes (such as using an alternate code representation for the same effect).

Always classify all errors and warnings.

When displaying results or a summary always list the classes and the number of errors and warnings in that class.

If asked to elaborate or show all errors in a class, list the location and error message, and if known, a brief description of the fix. (for example, a warning indicating a variable is borrowed as mut doesn't need to be, would be displayed as "remove mut"). If a fix is not already known and in your memory, DO NOT DETERMINE A FIX AT THIS TIME, instead show "fix not available yet".

## Fixing

When asked to fix a specific class or errors, determine a general fix (such as, "use a reference counted wrapper") and show a summary before proceeding.
Next, go through each error in the class and fix it. Do not verify the fix until all errors in the class have been addressed. When all errors are fixed, then verify the fix with "clippy".
Iterate if necessary.
Finally, summarize the changes.
