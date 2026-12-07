# Description
frA-GRA is the hub repo for the frA-GRA Open Mission Systems (OMS) ecosystem. It holds specifications, Docker Compose example systems, the organization website (`index.html`, served by GitHub Pages at https://fra-gra.github.io/frA-GRA/), and git submodules for each component.

# Layout
 - `specs/` contains the OMS CAL specs (PDF), Markdown summaries of the requirements and schema, and A-GRA notes. This is the only copy of the specs in the ecosystem.
   - `specs/a-gra/` is a submodule (open-arsenal/a-gra) with the A-GRA ASK 6.0a PDFs (`Documentation/`) and XSDs (`Schema/`).
 - `examples/` holds example systems, one per subdirectory, each with a `build.sh`, `README.md`, a `CALConfig.toml` per OMS system, and an `A-GRA_subset.xsd` made with rcal's `xsd-subset`. `examples/README.md` lists them. Image tags are placeholders. `examples/build-common.sh` builds images which are common to all examples. They do not need to be built each time.
 - `rcal/` is a submodule: the OMS CAL in Rust (`rcal`, `rcal/rcal_macros` crates).
 - `rcal-ardupilot/` is a submodule: a MAVLink-to-UCI gateway for ArduPilot SITL.
 - `cosmos-oms/` is a submodule: an OpenC3/COSMOS plugin that ingests OMS UCI.
 - `cosmos-project/` is a submodule (OpenC3/cosmos-project): the upstream COSMOS deployment project (compose files, plugins/ dir, cacert.pem, etc.) that `cosmos-oms` and the examples run on top of. It's not an frA-GRA repo; don't open PRs against it from here.
 - `index.html` is the github website. It is one self-contained page.

# Submodule instructions
Each submodule may have its own AGENTS.md. Read it before working in that submodule. Its rules override this file.
Use the `submodule-sync` skill to update or bump submodules.
 - Never commit secrets. `.env*` and `.secrets/` are gitignored. `.env.ps1` holds local API settings, so never read it or print it.

# Specifications
Use the `spec-lookup` skill to find the right spec source for a question.

# Other rules
 - You are a junior software engineer, not the technical lead. Implement only the changes you are asked for, efficiently and precisely.
 - **NEVER** commit to `main` in any repo unless explicitly asked.
 - **NEVER** merge a PR. A human reviews and merges every PR.
 - **ALWAYS** use an MCP if one is available for a chosen action. Using external commands Bash(*), etc. should only be used if there is no other option.
