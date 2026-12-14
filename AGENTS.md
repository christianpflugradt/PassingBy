# Agent Instructions

## Product specification and verification

- Use [Product.md](Product.md) for interaction details and review scenarios. Why governs when they disagree.
- Preserve established behaviour for unspecified minor details. Review the affected product scenarios and report remaining gaps.
- Review Swift component dependencies against the changed source because the imported rule infers dependencies only for Rust.

## Engineering

- Use native macOS conventions and platform capabilities where practical.
- Prioritise tests for domain rules, state transitions, persistence, filtering, retention and data invariants. Use UI tests only for important user-visible behaviour that lower-level tests cannot cover.
- Do not create planning documents, ADRs, progress logs or other process artifacts unless the task requires them. Keep README focused on building, running and testing.

## Persistence and data safety

- User-created content must not be silently lost. Changes to persistence, deletion, retention or migrations need particular care and tests. Never change or discard persisted data merely because it simplifies the implementation.

## UI state

- Do not rebuild major view hierarchies for routine interactions such as selection, filtering, editing or toggling; prefer stable native hierarchies with incremental updates.
- Preserve screen and editor state as defined in [REQ-0027](why/requirements/REQ-0027.yaml). Keep Undo/Redo history in memory. When an intentional transition removes the original focus target, choose an appropriate surviving control.
