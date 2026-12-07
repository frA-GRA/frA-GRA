---
name: submodule-sync
description: >
  Update frA-GRA's git submodules to their remote HEADs and know where submodule
  changes belong. Use when the user says "update the submodules", "sync
  submodules", "pull latest submodules", or "bump the submodule pointer".
---

1. `git submodule update --remote` pulls each submodule to its tracked
   branch's latest commit, in the working tree only.
2. Only stage a submodule pointer bump (`git add <submodule>`) when the user
   explicitly asks for it — the hub only records submodule pointers, it
   doesn't own their content.
3. Each submodule is its own repo. Any commit, branch, or PR for a submodule's
   own changes happens inside that submodule's checkout, never in the hub
   repo. The hub repo only ever gets a pointer-bump commit.
4. If a submodule has its own `AGENTS.md`, its rules override the hub's for
   work done inside it.
