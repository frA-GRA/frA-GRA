---
name: spec-lookup
description: >
  Find the right OMS/CAL/A-GRA specification source for a question, cheapest
  first. Use whenever a question touches CAL requirements, the Rust or C++
  CAL API, UCI schema types/messages, or A-GRA entity/ownship status, before
  opening any PDF or XSD.
---

Look things up in this order; read a PDF or XSD only when the summary below
it doesn't answer the question.

- **CAL requirements** — `specs/cal_cert_requirements.md`, then
  `specs/04_OMSC-SPC-001_*.pdf`
- **C++ CAL requirements** — `specs/cpp_cert_requirements.md`, then
  `specs/06_OMSC-SPC-008_*.pdf`
- **Rust CAL API** — `specs/rust_cal_specification.md` (AI-generated draft;
  trust the `rcal` code where they differ)
- **UCI schema types and messages** — `specs/schema_summary.md`, then the raw
  `.xsd`
- **A-GRA** — `specs/entity-status.md` and `specs/ownship-status.md`, then
  `specs/a-gra/Documentation/*.pdf` and `specs/a-gra/Schema/*.xsd`
