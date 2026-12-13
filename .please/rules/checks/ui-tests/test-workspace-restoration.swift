import AppKit
import SwiftUI
import PassingByCore

// @verifies REQ-0027
@MainActor func runWorkspaceRestorationTests() {
    let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    let suite = "PassingBy.WorkspaceTests." + UUID().uuidString
    let defaults = UserDefaults(suiteName: suite)!
    let persistence = WorkspacePersistence(url: directory.appendingPathComponent("workspace.json"))
    let window = NSWindow(
        contentRect: NSRect(x: 0, y: 0, width: 960, height: 620), styleMask: [.titled, .closable], backing: .buffered, defer: false)
    defer {
        window.orderOut(nil)
        window.contentView = nil
        defaults.removePersistentDomain(forName: suite)
        try? FileManager.default.removeItem(at: directory)
    }

    func check(_ condition: @autoclosure () -> Bool, _ message: String) {
        guard condition() else { fatalError(message) }
    }
    func settle() {
        RunLoop.current.run(until: Date().addingTimeInterval(0.18))
        window.contentView?.layoutSubtreeIfNeeded()
        RunLoop.current.run(until: Date().addingTimeInterval(0.12))
    }
    func visibleViews(_ view: NSView) -> [NSView] {
        if view.isHiddenOrHasHiddenAncestor { return [] }
        return [view] + view.subviews.flatMap(visibleViews)
    }
    func visible<T: NSView>(_ type: T.Type) -> [T] {
        visibleViews(window.contentView!).compactMap { $0 as? T }
    }
    func control(_ id: String) -> NSView {
        guard let view = visible(NSView.self).first(where: { $0.identifier?.rawValue == id }) else {
            fatalError("Missing visible control " + id)
        }
        return view
    }
    func noteEditor() -> NoteEditorTextView {
        let editors = visible(NoteEditorTextView.self)
        check(editors.count == 1, "Only the active Note editor may be visible")
        return editors[0]
    }
    func append(_ value: String, to text: NSTextView) {
        let manager = text.undoManager!
        manager.groupsByEvent = false
        text.breakUndoCoalescing()
        manager.beginUndoGrouping()
        text.insertText(value, replacementRange: NSRange(location: text.string.utf16.count, length: 0))
        manager.endUndoGrouping()
        text.breakUndoCoalescing()
    }
    func offset(_ scroll: NSScrollView) -> CGFloat {
        let document = scroll.documentView!
        return document.isFlipped
            ? scroll.contentView.bounds.minY - document.bounds.minY : document.bounds.maxY - scroll.contentView.bounds.maxY
    }
    func scroll(_ scroll: NSScrollView, to top: CGFloat) {
        let document = scroll.documentView!
        let clip = scroll.contentView
        clip.scroll(
            to: NSPoint(
                x: clip.bounds.minX, y: document.isFlipped ? document.bounds.minY + top : document.bounds.maxY - clip.bounds.height - top))
        scroll.reflectScrolledClipView(clip)
    }
    func present(_ state: WorkspaceState) {
        window.contentView = NSHostingView(rootView: WorkspacePresentation(state: state))
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
        settle()
    }

    let first = Note(title: "First", contentMarkdown: String(repeating: "First 🐦 body line\n", count: 180))
    let second = Note(title: "Second", contentMarkdown: String(repeating: "Second body line\n", count: 180))
    let category = PassingByCore.Label(name: "Calendar")
    let tasks = (0..<30).map { i in
        PassingByCore.Task(
            title: "To-do \(i)", taskDescription: i == 10 ? String(repeating: "Existing item text\n", count: 60) : "",
            createdAt: Date(timeIntervalSince1970: Double(i)), completedAt: i == 10 ? Date() : nil)
    }
    let today = Calendar.current.startOfDay(for: Date())
    let dates = (-1...2).map { i in
        DateItem(title: "Appointment \(i)", date: Calendar.current.date(byAdding: .day, value: i, to: today)!, labelID: category.id)
    }
    var workspace = Workspace(labels: [category], notes: [first, second], tasks: tasks, dates: dates)
    workspace.settings.maximumUpcomingDatesPerLabel = 1
    workspace.settings.dateDisplayMode = .byLabel
    try! persistence.save(workspace)
    let state = WorkspaceState(try! AppStore(persistence: persistence), defaults: defaults)
    state.destination = .note(first.id)
    present(state)

    let title = control("note-title") as! NSTextField
    check(window.firstResponder === title.currentEditor() && title.currentEditor() != nil, "New Note screen focuses the title")
    let titleEditor = title.currentEditor() as! NSTextView
    append(" title", to: titleEditor)
    let editor = noteEditor()
    window.makeFirstResponder(editor)
    append(" A", to: editor)
    let selection = NSRange(location: 290, length: 5)
    editor.setSelectedRange(selection)
    scroll(editor.enclosingScrollView!, to: 243)
    let noteOffset = offset(editor.enclosingScrollView!)
    check(noteOffset > 200, "The fixture provides a scrollable Note")

    state.destination = .note(second.id)
    settle()
    let other = noteEditor()
    check(other !== editor && !other.undoManager!.canUndo, "The second Note has its own native editor and Undo history")
    window.makeFirstResponder(other)
    append(" B", to: other)
    state.destination = .tasks
    state.showCompleted = true
    state.selectedTaskID = tasks[10].id
    settle()
    let selectedAction = "todos-\(tasks[10].id)-edit"
    let taskAction = visible(KeyboardActionButton.self).first { $0.restorationID == selectedAction }!
    window.makeFirstResponder(taskAction)
    let taskScroll = visible(WorkspaceScrollAnchor.Anchor.self).first { $0.destination == .tasks }!.enclosingScrollView!
    scroll(taskScroll, to: 380)
    let taskOffset = offset(taskScroll)
    check(taskOffset > 300, "The To-do fixture has a scrollable list")

    state.destination = .appointments
    state.showPast = true
    state.expanded = [category.id.uuidString]
    state.selectedAppointmentID = dates.last!.id
    settle()
    state.destination = .note(first.id)
    settle()
    check(noteEditor() === editor && window.firstResponder === editor, "Navigation keeps the native Note and restores editor focus")
    check(editor.selectedRange() == selection, "Navigation restores the Note text selection")
    check(abs(offset(editor.enclosingScrollView!) - noteOffset) < 2, "Navigation restores the Note scroll position")
    check(editor.undoManager!.canUndo, "Body Undo survives Note navigation")
    editor.undoManager!.undo()
    check(state.note(first.id)?.contentMarkdown == first.contentMarkdown, "Undo only affects the resumed Note")
    check(state.note(second.id)?.contentMarkdown == second.contentMarkdown + " B", "Undo cannot change a different Note")
    editor.undoManager!.redo()
    check(state.note(first.id)?.contentMarkdown == first.contentMarkdown + " A", "Redo restores the persisted Note edit")
    window.makeFirstResponder(title)
    let returnedTitleEditor = title.currentEditor() as! NSTextView
    check(returnedTitleEditor.undoManager!.canUndo, "Title Undo survives Note navigation independently of the body")
    check(returnedTitleEditor.tryToPerform(Selector(("undo:")), with: nil), "Native title Undo command is available")
    check(state.note(first.id)?.title == first.title, "Title Undo updates the persisted Note")
    check(returnedTitleEditor.tryToPerform(Selector(("redo:")), with: nil), "Native title Redo command is available")
    check(state.note(first.id)?.title == first.title + " title", "Title Redo restores the title only")

    state.change { $0.tasks.removeFirst() }
    state.destination = .tasks
    settle()
    check(
        (window.firstResponder as? KeyboardActionButton)?.restorationID == selectedAction,
        "To-do focus follows item identity when row order changes")
    check(state.showCompleted && state.selectedTaskID == tasks[10].id, "To-do visibility and selection survive navigation")
    let returnedList = visible(WorkspaceScrollAnchor.Anchor.self).first { $0.destination == .tasks }!.enclosingScrollView!
    check(abs(offset(returnedList) - taskOffset) < 2, "Navigation restores the list scroll position")

    let countBeforeDraft = state.workspace.tasks.count
    let draftID = state.createTask()
    state.editingTaskID = draftID
    settle()
    let draftForm = visibleViews(window.attachedSheet!.contentView!).compactMap { $0 as? ItemEditorForm }.first!
    let draftTitle = draftForm.titleField.currentEditor() as! NSTextView
    append(" draft", to: draftTitle)
    state.destination = .help
    settle()
    check(visibleViews(window.attachedSheet!.contentView!).contains { $0 === draftForm }, "Navigation keeps the open item editor")
    check(state.taskDraft?.title == "New To-do draft" && draftTitle.undoManager!.canUndo, "Navigation keeps draft edits and Undo in memory")
    draftForm.cancelOperation(nil)
    settle()
    check(
        window.attachedSheet == nil && state.taskDraft == nil && state.workspace.tasks.count == countBeforeDraft,
        "Explicit cancellation discards the draft without affecting saved items")

    state.destination = .note(first.id)
    settle()
    window.makeFirstResponder(editor)
    editor.setSelectedRange(selection)
    scroll(editor.enclosingScrollView!, to: noteOffset)
    state.flush()
    window.contentView = nil
    settle()
    let reopened = WorkspaceState(try! AppStore(persistence: persistence), defaults: defaults)
    present(reopened)
    let reopenedEditor = noteEditor()
    check(reopened.destination == .note(first.id) && reopenedEditor !== editor, "A fresh workspace opens the last available Note")
    check(
        window.firstResponder === reopenedEditor && reopenedEditor.selectedRange() == selection, "Restart restores Note focus and selection"
    )
    check(abs(offset(reopenedEditor.enclosingScrollView!) - noteOffset) < 2, "Restart restores Note scroll position")
    check(!reopenedEditor.undoManager!.canUndo && !reopenedEditor.undoManager!.canRedo, "Restart clears Undo and Redo")
    check(reopened.note(first.id)?.contentMarkdown == first.contentMarkdown + " A", "Existing edits survive restart")
    check(reopened.showCompleted && reopened.selectedTaskID == tasks[10].id, "Restart restores To-do selection and visibility")
    check(
        reopened.showPast && reopened.expanded == [category.id.uuidString] && reopened.selectedAppointmentID == dates.last!.id,
        "Restart restores Appointment selection, visibility and expanded groups")

    reopened.change { $0.settings.appLockEnabled = true }
    window.makeFirstResponder(reopenedEditor)
    append(" retained", to: reopenedEditor)
    reopened.lockNow()
    settle()
    check(visible(NoteEditorTextView.self).isEmpty && visible(KeyboardActionButton.self).isEmpty, "App Lock conceals the workspace")
    let locked = WorkspaceState(try! AppStore(persistence: persistence), defaults: defaults)
    let lockedWindow = NSWindow(contentRect: window.frame, styleMask: [.titled], backing: .buffered, defer: false)
    lockedWindow.contentView = NSHostingView(rootView: WorkspacePresentation(state: locked))
    lockedWindow.contentView?.layoutSubtreeIfNeeded()
    check(
        locked.isLocked && locked.destination == .note(first.id)
            && !visibleViews(lockedWindow.contentView!).contains(where: { $0 is NoteEditorTextView || $0 is KeyboardActionButton }),
        "A locked launch remembers its destination without mounting private controls")
    reopened.change { $0.settings.appLockEnabled = false }
    settle()
    check(
        noteEditor() === reopenedEditor && reopenedEditor.undoManager!.canUndo,
        "Concealing the workspace keeps its editing sessions in memory")

    reopenedEditor.setSelectedRange(selection)
    reopened.flush()
    window.contentView = nil
    settle()
    var editedOutsideTheSession = try! persistence.load()
    editedOutsideTheSession.notes[0].contentMarkdown = "🐦"
    try! persistence.save(editedOutsideTheSession)
    let shortened = WorkspaceState(try! AppStore(persistence: persistence), defaults: defaults)
    present(shortened)
    check(noteEditor().selectedRange() == NSRange(location: 2, length: 0), "Restart clamps the stored range against the new UTF-16 length")

    shortened.destination = .tasks
    shortened.editingTaskID = tasks[10].id
    settle()
    let originalSheet = window.attachedSheet!
    let originalDescription = visibleViews(originalSheet.contentView!).compactMap { $0 as? NSTextView }
        .first { $0.identifier?.rawValue == "editor-description" }!
    originalSheet.makeFirstResponder(originalDescription)
    append(" persisted", to: originalDescription)
    originalDescription.setSelectedRange(NSRange(location: 200, length: 3))
    scroll(originalDescription.enclosingScrollView!, to: 175)
    let itemOffset = offset(originalDescription.enclosingScrollView!)
    check(itemOffset > 150, "The existing-item fixture has a scrollable Description")
    settle()
    check(originalSheet.firstResponder === originalDescription, "The original sheet is editing the Description")
    let savedItemEditor = WorkspaceInteraction.loadPosition("interaction.taskEditor.\(tasks[10].id)", from: defaults)
    check(
        savedItemEditor.focus == "editor-description"
            && savedItemEditor.selections["editor-description"]?.within(1000) == NSRange(location: 200, length: 3),
        "The sheet saves focus and selection before reopening: \(savedItemEditor)")
    let reopenedItem = WorkspaceState(try! AppStore(persistence: persistence), defaults: defaults)
    check(reopenedItem.editingTaskID == tasks[10].id, "Restart remembers an open existing-item editor")
    let itemWindow = NSWindow(contentRect: window.frame, styleMask: [.titled, .closable], backing: .buffered, defer: false)
    itemWindow.contentView = NSHostingView(rootView: WorkspacePresentation(state: reopenedItem))
    itemWindow.makeKeyAndOrderFront(nil)
    settle()
    let reopenedSheet = itemWindow.attachedSheet!
    let restoredDescription = visibleViews(reopenedSheet.contentView!).compactMap { $0 as? NSTextView }
        .first { $0.identifier?.rawValue == "editor-description" }!
    check(
        reopenedSheet.firstResponder === restoredDescription && restoredDescription.selectedRange() == NSRange(location: 200, length: 3),
        "Restart restores focus and text selection by item and control identity. Focus: \(String(describing: reopenedSheet.firstResponder)); selection: \(restoredDescription.selectedRange())"
    )
    check(abs(offset(restoredDescription.enclosingScrollView!) - itemOffset) < 2, "Restart restores the item Description scroll position")
    check(
        restoredDescription.string.hasSuffix(" persisted") && !restoredDescription.undoManager!.canUndo,
        "Existing item edits survive without Undo history")
    reopenedItem.closeTaskEditing()
    shortened.closeTaskEditing()
    settle()
    itemWindow.orderOut(nil)
    itemWindow.contentView = nil
    shortened.destination = .note(first.id)
    settle()
    shortened.change { $0.deleteNote(first.id) }
    settle()
    check(
        shortened.destination == .dashboard && visible(NoteEditorTextView.self).isEmpty, "Deleting the active Note falls back to Dashboard")
    print("Workspace restoration tests passed")
}
