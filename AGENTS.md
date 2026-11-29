# Agent Instructions

## Product specification and verification

- Start with [Why](why/README.md) and read the relevant requirements, decisions, components and contracts before changing behaviour, boundaries or interfaces. Use [Product.md](Product.md) for interaction details and review scenarios. Why governs when they disagree.
- Define intentional changes in Why first. Update the affected code, guide, contract and verification evidence together. Preserve artifact IDs and follow the linked Why specification. Cite requirements using `@verifies` only where the test assertions exercise them.
- Preserve established behaviour for unspecified minor details. For material ambiguities or implementation discrepancies, inspect tests and history and bring a concrete proposal to the owner. Review the affected product scenarios and report remaining gaps.
- Synchronize with `mise exec -- please sync --yes`. Run `mise exec -- please run --at pre-commit --checks-only` for local Why checks. CI also runs the checks. Review Swift component dependencies against the changed source because the imported rule infers dependencies only for Rust.

## Engineering

- Use native macOS conventions and platform capabilities where practical. A small amount of duplication beats premature abstraction.
- Prioritise tests for domain rules, state transitions, persistence, filtering, retention and data invariants. Use UI tests only for important user-visible behaviour that lower-level tests cannot cover.
- Do not create planning documents, ADRs, progress logs or other process artifacts unless the task requires them. Keep README focused on building, running and testing.

## Persistence and data safety

- User-created content must not be silently lost. Changes to persistence, deletion, retention or migrations need particular care and tests. Never change or discard persisted data merely because it simplifies the implementation.

## UI state

- Do not rebuild major view hierarchies for routine interactions such as selection, filtering, editing or toggling; prefer stable native hierarchies with incremental updates.
- Preserve screen and editor state as defined in [REQ-0027](why/requirements/REQ-0027.yaml). Keep Undo/Redo history in memory. When an intentional transition removes the original focus target, choose an appropriate surviving control.
