# Saved workspace compatibility

Passing By reads and updates `~/Library/Application Support/Passing By/workspace.json`. It migrates an older `Passing by` directory and prefers an existing canonical workspace. Only a genuinely missing workspace starts empty. An unreadable or undecodable current file produces an error and remains intact. When replacing an existing readable file, the app keeps the preceding readable bytes at `workspace.json.backup`.

Updates accept saved workspaces from previous releases. Every added persisted field defaults safely if absent. Unrecognised field names do not prevent loading, and supported existing content and settings survive an ordinary save and reopen, subject to the user's retention settings. The compatibility promise covers the app opening older data. Workspace JSON has no public write interface, downgrade guarantee or commitment to retain unrecognised fields on save. Native App Lock guards access through the app UI. The workspace file is unencrypted.

The [historical fixtures](../../../Sources/PassingByTests/Fixtures/README.md) record representative existing layouts. Their [round-trip tests](../../../Sources/PassingByTests/HistoricalWorkspaceTests.swift) anchor compatibility without freezing the complete internal serialization shape.
