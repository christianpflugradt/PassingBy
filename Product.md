# Passing By product guide

[Why](why/README.md) records the binding requirements, decisions and interface commitments. This guide supplies the interaction details and the review scenarios those requirements use. Passing By is an external working memory for information that matters now. Prefer a native, calm interface, minimal required fields and direct access to current work. Keep the work needed to organise information smaller than the work of capturing it.

## Scope boundaries

- Use the Mac app for capture and editing. Scope excludes web, mobile, server, system-wide capture shortcuts, floating capture, menu-bar capture, and global search.
- Keep Notes flat and directly accessible. Scope excludes folders, projects, nesting, archives, Note history, rich-text Markdown editing and Markdown previews.
- Keep To-dos lightweight. Their title is required, with optional description and Category. Scope excludes priorities, due dates or times, subtasks, project assignment, and recurrence on individual To-dos.
- Appointments have a title and one date, with optional description and Category. Scope excludes structured times, durations, event timezones, recurrence, reminders, notifications, calendar views, calendar synchronisation and Nextcloud integration. A relevant time can go in the description.
- Scope excludes attachment management, sharing, integrations for synchronising user data, multi-user features and plugins. Dashboard excludes widgets, charts, trends, productivity scores and gamification.

## Desktop controls

| Command | Behaviour |
| --- | --- |
| `Cmd+1` / `Cmd+2` / `Cmd+3` | Open Dashboard, To-dos or Appointments. |
| `Cmd+4` through `Cmd+9` | Open one of the first six visible Notes in saved order. |
| `Cmd+0` / `Cmd+,` | Open Help or Settings. |
| `Option+Cmd+S` | Focus the current sidebar entry. Up/Down moves between entries, Enter opens and focuses the destination, and Escape returns to the previous control. |
| `Option+Cmd+F` | Open the global Category chooser. Up/Down moves, Enter applies and Escape cancels. Restore previous focus when it survives the filter change, otherwise focus the main content. |
| `Cmd+N` | Open a new To-do or Appointment draft on its screen. Create a Note elsewhere. |
| `Shift+Cmd+N` | Create a Note from any screen. |
| `Option+Cmd+R` | Reorder all Notes by dragging, including those hidden by the current Category. |
| `Cmd+Delete` | Confirm deletion of the current or selected item when its identity is unambiguous. |
| `Shift+Cmd+T` | Focus the open Note title. |
| `Cmd+F` / `Cmd+G` / `Shift+Cmd+G` | Find in the open Note, find next or find previous. |
| `Cmd+Plus` / `Cmd+Minus` | Zoom the current screen or Note. Give brief feedback at a limit. |
| `Shift+Cmd+L` | Lock the app if App Lock is enabled. |
| `F1`, or `Fn+F1` | Open or close the floating shortcut panel for the current screen or dialog. |
| `Cmd+?` | Open the standard macOS Help menu. |

Use an icon rail with native symbols, tooltips and a clear selection. Dashboard opens when the saved destination is unavailable. Show Notes directly followed by New Note, and anchor Settings at the bottom. Keep the rail and global Category chooser outside the main Tab loop. Native menus expose commands where applicable. Help points to contextual shortcuts. The shortcut panel gives an open item editor priority, marks commands unavailable during the dialog and restores previous focus and selection on dismissal. It handles its own commands while open.

### Views and forms

- Show the global filter in Dashboard, To-dos and Appointments. Use one segmented control with one to four configured Categories and a compact picker otherwise. The displayed selection makes the current context clear. All is a filter state. A Note's item Category remains a picker.
- Use a compact Note header with icon, title, Category and delete controls over the Markdown editor. New Notes start as “Untitled Note” with the `doc.text` icon and focus in the title. Old Note order falls back to creation time. Present the curated icon choices in a 7 × 7 picker.
- In a Note, traverse title, Category, editor, delete and icon. Inside the source editor, Tab and Shift-Tab indent or outdent and Control-Tab and Control-Shift-Tab leave the editor. Escape leaves focus in the editor. Preserve native Dictation where available and keep large Notes usable. Highlight headings, lists, emphasis, links, inline and fenced code, and block quotes. Click a task checkbox to switch the marker between `[ ]` and `[x]`, including markers originally written as `[X]`. The status bar shows line, column, word count and character count for the source.
- Use temporary native editors for To-dos and Appointments. New drafts start with the title selected, using “New To-do” or “New Appointment” and today as the Appointment date. Done, Return in Title or Cmd+Enter accepts a draft. Return in Description inserts a line break. Escape or closing discards a new draft and keeps changes already made to existing items. Normalise blank titles when accepting a draft or leaving an existing item. Traverse Title, Appointment Date if present, Description, Category and Done, then restore focus to the originating or nearest surviving control on dismissal.
- Resume an open existing-item editor after restart when its item remains available. Reopen with the saved control and editing position. Creation drafts last only for the current app session.
- Show separate edit and delete actions in full lists. Provide a read-only, scrollable description popover when description text is present. Use restrained Category colour cues. Keep the absolute Appointment date visible or accessible, with relative time prominent where useful. Sort By Category rows by date, show the group colour where applicable and include a dedicated Uncategorized group.
- Place open To-dos on Dashboard's left and upcoming Appointments on the right, with aligned headings and restrained content width. Put the three lifetime counts in a compact status bar with the labels Days Passed, To-dos Completed and Appointments Passed.

### Settings details

- In order, use Dashboard, To-dos, Appointments, Notes, Categories, Text Editing, Data and Security, followed by maintenance actions where appropriate. Keep simple settings, Categories and Scheduled To-dos inline. Use native dialogs for import, Recently Deleted and substitution management. Keep navigation visible while scrolling. Use a stable position in the scroll area to determine the active entry. Expose its state to VoiceOver and keep reading-order traversal available without Full Keyboard Access.
- The Default Category starts Uncategorized. The weekday override starts off with Monday–Friday, 08:00–17:00. End at or before start, no selected weekdays or no chosen Category makes it inactive. An explicit Uncategorized choice is valid. Resolve the override by the time the draft opens, independently of the Appointment date. The TSV default is separate and starts Uncategorized.
- Scheduled To-dos support every week or every two weeks on one weekday, anchored to the first occurrence, or the first day, first weekday, last day or last weekday of each month. A weekday is Monday through Friday. Evaluate schedules on launch and while open. Scheduling offers creation, inspection and deletion, without editing or pausing definitions.
- Note defaults are line numbers and spell checking on, four spaces for indentation, and automatic correction, Smart Quotes and Smart Dashes off. Indentation options are two, four or eight spaces.
- Lock Now and the keyboard command lock immediately. Inactivity locking defaults off, with a delay setting of 1–120 minutes and a default of five. Time with the app active does not count as inactivity. App Lock covers the whole UI. Category-specific privacy is outside scope.
- In Recently Deleted show the newest deletion first with type, title and deletion date. Confirmations explain the recovery window. Preview full content as read-only selectable text, showing Notes as raw Markdown. Restore immediately, keep the sheet open and explain when Show Completed To-dos or Show past is needed. Preserve former order where practical. After a restore, use a later completion or updated Appointment date when it supersedes the restoration date for retention. Closing with Done or Escape returns focus to the action that opened the sheet. Discarded drafts, deleted Categories and deleted schedule definitions never enter recovery. Recovery supports individual restoration without bulk restore or manual permanent deletion.

## Smart Substitutions

Enable matching only in Note titles and Markdown and in To-do or Appointment titles and descriptions. Settings fields, Categories, import and technical controls use literal input. A match must result from typing, with no recursive match in the same edit. Preserve the typed boundary for Automatic matching. A Note Tab inserts indentation, with its first space acting as the boundary. Form Tab moves focus. Title Return keeps its normal acceptance behaviour.

- **Explicit input.** Type `|input|`. The closing delimiter must be typed. The opening delimiter starts the field or a whitespace-delimited token, optionally after up to eight opening brackets or quotes from `(`, `[`, `{`, `"` and `'`. Inside the delimiters, escape a pipe as `\|` and a backslash as `\\`. A backslash immediately before the opening delimiter leaves the sequence literal, including that backslash.
- **Automatic input.** Match the longest eligible whole input starting at the beginning of the field or after whitespace, and ending immediately before a newly typed space, tab or line break. Punctuation alone cannot trigger it. A suffix of an identifier, URL or path cannot match.
- **Protected Markdown.** Backtick and tilde fences of at least three characters at the start of a line may follow indentation, blockquote markers or a list prefix. An opener may have a language label. Protect opener and closer lines and unclosed fences. A closer repeats the opener's character and blockquote depth, meets or exceeds its width, and permits only trailing whitespace. Do not strip list prefixes from lines inside code. The closing indentation limit is three columns beyond the recognized list prefix, with four-column tab stops. Blockquote markers allow at most three leading columns and one optional following space. Treat indented or ambiguous openers conservatively. Outside fences, unescaped backtick runs open inline code, including across line breaks, until an equal-width run closes them.
- **Custom mappings.** Accept 1–10 Swift Characters and at most 256 UTF-16 units for the input without trimming or normalisation. Reject Unicode-equivalent duplicates (including built-ins), surrounding whitespace, pipes, backticks, control characters, tabs and line breaks. Interior spaces are valid. Replacement text must be nonempty, differ from the input and fit in 16,384 UTF-16 units, including multiline and Unicode replacements.
- **Management.** List built-ins before custom mappings under Input, Replacement and Automatic. Space on a selected row toggles Automatic. New Custom Mapping opens a draft, and Add Custom Mapping accepts a valid draft. Edits save when valid. Show an inline error for invalid input. Return inserts a newline in Replacement. Done or Escape restores focus to Manage Substitutions.
- **Responsiveness.** Match against a bounded suffix at the insertion point. Use cached rules and Markdown context. A cold lookup or earlier fence edit can require reading the prefix. Keep editing responsive on a representative large Note with several hundred mappings.

### Built-in catalog

All entries support explicit syntax when the feature is on. The Automatic column is the initial setting.

| Input | Replacement | Automatic default |
|---|---|---|
| `:)` | 🙂 | On |
| `:-)` | 🙂 | On |
| `:(` | 🙁 | On |
| `:-(` | 🙁 | On |
| `;)` | 😉 | On |
| `;-)` | 😉 | On |
| `:D` | 😃 | On |
| `:-D` | 😃 | On |
| `:P` | 😛 | On |
| `:-P` | 😛 | On |
| `:O` | 😮 | On |
| `:-O` | 😮 | On |
| `:'(` | 😢 | On |
| `:-/` | 😕 | On |
| `:-\|` | 😐 | On |
| `8-)` | 😎 | On |
| `(c)` | © | On |
| `(r)` | ® | On |
| `(tm)` | ™ | On |
| `<3` | ❤️ | On |
| `->` | → | Off |
| `<-` | ← | Off |
| `<->` | ↔ | Off |
| `=>` | ⇒ | Off |
| `<=` | ≤ | Off |
| `>=` | ≥ | Off |
| `<=>` | ⇔ | Off |
| `-->` | ⟶ | Off |
| `<--` | ⟵ | Off |
| `==>` | ⟹ | Off |
| `!=` | ≠ | Off |
| `~=` | ≈ | Off |
| `===` | ≡ | Off |
| `+-` | ± | Off |
| `+/-` | ± | Off |
| `-+` | ∓ | Off |
| `...` | … | Off |
| `--` | – | Off |
| `---` | — | Off |
| `1/2` | ½ | Off |
| `1/4` | ¼ | Off |
| `3/4` | ¾ | Off |
| `sqrt` | √ | Off |
| `&&` | ∧ | Off |
| `\|\|` | ∨ | Off |
| `:=` | ≔ | Off |
| `::=` | ≔ | Off |
| `~~>` | ⇝ | Off |
| `\|->` | ↦ | Off |
| `:\|` | 😐 | Off |
| `:/` | 😕 | Off |
| `8)` | 😎 | Off |
| `</3` | 💔 | Off |
| `(p)` | ℗ | Off |
| `(x)` | ☒ | Off |
| `( )` | ☐ | Off |
| `(*)` | ★ | Off |
| `(+)` | ⊕ | Off |
| `(i)` | ℹ️ | Off |
| `(!)` | ❗ | Off |
| `(?)` | ❓ | Off |

## Product review scenarios

Use the scenarios relevant to the change and its regression risks. Use a disposable workspace for review and check affected requirements and their cited tests. The following also supply manual evidence for requirements that span the whole shipped product.

### Offline and scope checks

1. Disconnect networking and launch the packaged app with a clean macOS account or disposable workspace. Create and reopen all three item types, filter them, change Settings, import a local TSV, and quit and restart to check that changes survive. Confirm no service sign-in or online dependency is required. Use local-only test content.
2. Review the shipped app's screens, menus, data model and dependencies against [scope boundaries](#scope-boundaries). Check for hidden capture entry points, stored extra item concepts, sync or account flows, and new dependencies on background services. The release candidate must remain usable offline. The **scope check** applies to the code review as well as the packaged app.

### Desktop interaction checks

1. Traverse the sidebar and Category chooser by keyboard. Check the root and Note shortcuts when reordering or filtering changes visibility. Confirm the selected destination and tooltips remain usable and that the chooser and help restore focus and selection after dismissal.
2. Open, accept and discard each draft from Title and from other fields. Open contextual help with a dialog active, exercise focus restoration, and confirm guarded deletion never targets the wrong item. Inspect light and dark appearance and check native menu dispatch and VoiceOver labels.
3. Switch between two Notes and other screens while different caret, selection, scroll and Undo states are present. Reopen the app with a Note or existing-item editor open and verify destination, selection, focus and scroll. Exercise an unavailable saved target and confirm Undo and Redo start empty after reopening.
4. With App Lock enabled, check fresh launch, manual lock, quick return from inactivity, expiry while inactive and system sleep. Confirm authentication is native and while locked no workspace, Note shortcuts, recovery sheet or previous screen content is exposed.
