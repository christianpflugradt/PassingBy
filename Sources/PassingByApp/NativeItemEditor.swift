import AppKit
import Combine
import SwiftUI
import PassingByCore

/// A stable native form with an explicit key loop, independent of system button tabbing preferences.
struct NativeItemEditor: NSViewRepresentable {
    @Binding var title: String
    @Binding var description: String
    let labels: [PassingByCore.Label]
    var substitutionSettings = SmartSubstitutionSettings()
    @Binding var categoryID: UUID?
    var date: Binding<Date>? = nil
    var restoration: ItemEditorRestoration? = nil
    let onDone: () -> Void
    let onClose: () -> Void

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeNSView(context: Context) -> ItemEditorForm {
        let form = ItemEditorForm(hasDate: date != nil, restoration: restoration)
        context.coordinator.form = form
        form.titleField.delegate = context.coordinator
        form.descriptionView.delegate = context.coordinator
        form.categoryPicker.target = context.coordinator
        form.categoryPicker.action = #selector(Coordinator.categoryChanged)
        form.datePicker.target = context.coordinator
        form.datePicker.action = #selector(Coordinator.dateChanged)
        form.doneButton.target = context.coordinator
        form.doneButton.action = #selector(Coordinator.done)
        form.onDone = { context.coordinator.done() }
        form.onClose = { context.coordinator.close() }
        updateNSView(form, context: context)
        return form
    }

    func updateNSView(_ form: ItemEditorForm, context: Context) {
        context.coordinator.parent = self
        form.titleField.substitutionSettings = substitutionSettings
        form.descriptionView.substitutionSettings = substitutionSettings
        // Do not replace text during ordinary typing: preserve selection and native Undo.
        if form.titleField.stringValue != title { form.titleField.stringValue = title }
        if form.descriptionView.string != description { form.descriptionView.string = description }
        if let date, form.datePicker.dateValue != date.wrappedValue { form.datePicker.dateValue = date.wrappedValue }
        if context.coordinator.labels != labels {
            context.coordinator.labels = labels
            form.categoryPicker.removeAllItems()
            form.categoryPicker.addItems(withTitles: ["Uncategorized"] + labels.map(\.name))
        }
        let index = labels.firstIndex(where: { $0.id == categoryID }).map { $0 + 1 } ?? 0
        if form.categoryPicker.indexOfSelectedItem != index { form.categoryPicker.selectItem(at: index) }
    }

    @MainActor final class Coordinator: NSObject, NSTextFieldDelegate, NSTextViewDelegate {
        var parent: NativeItemEditor
        weak var form: ItemEditorForm?
        var labels: [PassingByCore.Label]? = nil
        init(_ parent: NativeItemEditor) { self.parent = parent }

        func controlTextDidChange(_ notification: Notification) {
            guard let field = notification.object as? NSTextField else { return }
            parent.title = field.stringValue
        }
        func textDidChange(_ notification: Notification) {
            guard let text = notification.object as? NSTextView else { return }
            parent.description = text.string
        }
        func control(_ control: NSControl, textView: NSTextView, doCommandBy selector: Selector) -> Bool {
            if selector == #selector(NSResponder.insertNewline(_:)) { done(); return true }
            if selector == #selector(NSResponder.cancelOperation(_:)) { close(); return true }
            return false
        }
        @objc func categoryChanged() {
            guard let form else { return }
            let index = form.categoryPicker.indexOfSelectedItem - 1
            parent.categoryID = parent.labels.indices.contains(index) ? parent.labels[index].id : nil
        }
        @objc func dateChanged() {
            guard let form else { return }
            parent.date?.wrappedValue = form.datePicker.dateValue
        }
        func close() {
            commitFields()
            parent.onClose()
        }
        @objc func done() {
            commitFields()
            parent.onDone()
        }
        private func commitFields() {
            // Commit the field editor before reading bindings, including a just-typed date component.
            form?.window?.makeFirstResponder(form?.doneButton)
            if let form {
                parent.title = form.titleField.stringValue
                parent.description = form.descriptionView.string
                parent.date?.wrappedValue = form.datePicker.dateValue
            }
        }
    }
}

struct ItemEditorRestoration {
    let defaults: UserDefaults
    let key: String
}

@MainActor final class ItemEditorForm: NSView {
    let titleField = SubstitutionTextField(string: "")
    fileprivate let descriptionView = ItemDescriptionTextView()
    fileprivate let categoryPicker = ItemCategoryPopUpButton()
    let datePicker = NSDatePicker()
    fileprivate let doneButton = ItemDoneButton(title: "Done", target: nil, action: nil)
    var onDone: (() -> Void)?
    var onClose: (() -> Void)?
    private var focusedInitially = false
    private weak var previousResponder: NSResponder?
    private weak var presentingWindow: NSWindow?
    private let restoration: ItemEditorRestoration?
    private var position = WorkspaceInteraction.Position()
    private var observation: AnyCancellable?

    init(hasDate: Bool, restoration: ItemEditorRestoration? = nil) {
        self.restoration = restoration
        super.init(frame: .zero)
        titleField.identifier = .init("editor-title")
        descriptionView.identifier = .init("editor-description")
        categoryPicker.identifier = .init("editor-category")
        datePicker.identifier = .init("editor-date")
        doneButton.identifier = .init("editor-done")
        titleField.setAccessibilityLabel("Title")
        descriptionView.setAccessibilityLabel("Description")
        categoryPicker.setAccessibilityLabel("Category")
        datePicker.setAccessibilityLabel("Date")
        datePicker.datePickerStyle = .textFieldAndStepper
        datePicker.datePickerElements = .yearMonthDay
        datePicker.datePickerMode = .single
        descriptionView.isRichText = false
        descriptionView.allowsUndo = true
        descriptionView.font = .systemFont(ofSize: NSFont.systemFontSize)
        descriptionView.isVerticallyResizable = true
        descriptionView.isHorizontallyResizable = false
        descriptionView.autoresizingMask = [.width]
        descriptionView.textContainer?.widthTracksTextView = true
        descriptionView.textContainerInset = NSSize(width: 5, height: 5)
        let scroll = NSScrollView()
        scroll.borderType = .bezelBorder
        scroll.hasVerticalScroller = true
        scroll.documentView = descriptionView
        scroll.translatesAutoresizingMaskIntoConstraints = false
        scroll.heightAnchor.constraint(equalToConstant: 104).isActive = true
        titleField.translatesAutoresizingMaskIntoConstraints = false
        titleField.widthAnchor.constraint(greaterThanOrEqualToConstant: 260).isActive = true

        var rows: [[NSView]] = [[NSTextField(labelWithString: "Title"), titleField]]
        if hasDate { rows.append([NSTextField(labelWithString: "Date"), datePicker]) }
        rows.append([NSTextField(labelWithString: "Description"), scroll])
        rows.append([NSTextField(labelWithString: "Category"), categoryPicker])
        let grid = NSGridView(views: rows)
        grid.rowSpacing = 16
        grid.columnSpacing = 16
        grid.column(at: 0).xPlacement = .leading
        grid.column(at: 1).xPlacement = .fill
        for index in rows.indices { grid.cell(atColumnIndex: 0, rowIndex: index).yPlacement = .top }
        grid.translatesAutoresizingMaskIntoConstraints = false
        doneButton.translatesAutoresizingMaskIntoConstraints = false
        doneButton.bezelStyle = .rounded
        addSubview(grid)
        addSubview(doneButton)
        NSLayoutConstraint.activate([
            grid.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 24),
            grid.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -24),
            grid.topAnchor.constraint(equalTo: topAnchor, constant: 24),
            doneButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -24),
            doneButton.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -16),
        ])
        titleField.nextKeyView = hasDate ? datePicker : descriptionView
        if hasDate { datePicker.nextKeyView = descriptionView }
        descriptionView.nextKeyView = categoryPicker
        categoryPicker.nextKeyView = doneButton
        doneButton.nextKeyView = titleField
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        guard let window, !focusedInitially else { return }
        focusedInitially = true
        presentingWindow = window.sheetParent
        previousResponder = presentingWindow?.firstResponder
        // SwiftUI attaches the sheet before establishing its initial responder.
        DispatchQueue.main.async { [weak self, weak window] in
            guard let self, let window, self.window === window else { return }
            window.autorecalculatesKeyViewLoop = false
            window.initialFirstResponder = self.titleField
            self.restorePosition(in: window)
            if self.restoration != nil {
                let center = NotificationCenter.default
                self.observation = center.publisher(for: NSWindow.didUpdateNotification)
                    .merge(with: center.publisher(for: NSApplication.willTerminateNotification))
                    .merge(with: center.publisher(for: NSTextView.didChangeSelectionNotification))
                    .merge(with: center.publisher(for: NSView.boundsDidChangeNotification))
                    .sink { [weak self, weak window] notification in
                        guard let self, let window else { return }
                        let sender = notification.object as AnyObject?
                        guard
                            notification.name == NSApplication.willTerminateNotification || sender === window
                                || sender === self.descriptionView || sender === self.titleField.currentEditor()
                                || sender === self.descriptionView.enclosingScrollView?.contentView
                        else { return }
                        self.capturePosition()
                    }
                self.descriptionView.enclosingScrollView?.contentView.postsBoundsChangedNotifications = true
            }
        }
    }

    private var editingControls: [NSView] {
        let controls: [NSView] = [titleField, descriptionView, categoryPicker, doneButton]
        return datePicker.superview == nil ? controls : controls + [datePicker]
    }

    private func restorePosition(in window: NSWindow) {
        if let restoration { position = WorkspaceInteraction.loadPosition(restoration.key, from: restoration.defaults) }
        let target = editingControls.first { $0.identifier?.rawValue == position.focus } ?? titleField
        window.initialFirstResponder = target
        window.makeFirstResponder(target)
        if let selection = position.selections["editor-description"] {
            descriptionView.setSelectedRange(selection.within(descriptionView.string.utf16.count))
        }
        if target === titleField {
            if let selection = position.selections["editor-title"], let text = titleField.currentEditor() as? NSTextView {
                text.setSelectedRange(selection.within(text.string.utf16.count))
            } else {
                titleField.selectText(nil)
            }
        }
        if let offset = position.scroll, let scroll = descriptionView.enclosingScrollView {
            WorkspaceInteraction.restoreOffset(offset, in: scroll)
        }
    }

    private func capturePosition() {
        guard let restoration, let window else { return }
        let previous = position
        if let responder = window.firstResponder,
            let control = editingControls.first(where: { view in
                view === responder || (view as? NSControl)?.currentEditor() === responder
                    || ((responder as? NSView)?.isDescendant(of: view) == true)
            })
        {
            position.focus = control.identifier?.rawValue
        }
        if let text = titleField.currentEditor() as? NSTextView {
            position.selections["editor-title"] = WorkspaceInteraction.Selection(text.selectedRange())
        }
        position.selections["editor-description"] = WorkspaceInteraction.Selection(descriptionView.selectedRange())
        if let scroll = descriptionView.enclosingScrollView { position.scroll = WorkspaceInteraction.offset(in: scroll) }
        if position != previous { WorkspaceInteraction.savePosition(position, key: restoration.key, in: restoration.defaults) }
    }

    override func viewWillMove(toWindow newWindow: NSWindow?) {
        if newWindow == nil {
            capturePosition()
            observation = nil
        }
        if newWindow == nil, let presentingWindow, let previousResponder {
            DispatchQueue.main.async { [weak presentingWindow, weak previousResponder] in
                guard let presentingWindow, presentingWindow.attachedSheet == nil else { return }
                presentingWindow.makeFirstResponder(previousResponder)
            }
        }
        super.viewWillMove(toWindow: newWindow)
    }

    override func cancelOperation(_ sender: Any?) { onClose?() }

    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        if event.charactersIgnoringModifiers == "\r", event.modifierFlags.intersection(.deviceIndependentFlagsMask) == .command {
            onDone?()
            return true
        }
        return super.performKeyEquivalent(with: event)
    }
}

@MainActor private final class ItemDescriptionTextView: SubstitutionTextView {
    private let editingHistory = UndoManager()
    override var undoManager: UndoManager? { editingHistory }

    override func insertTab(_ sender: Any?) { window?.selectNextKeyView(self) }
    override func insertBacktab(_ sender: Any?) { window?.selectPreviousKeyView(self) }
}

@MainActor private final class ItemCategoryPopUpButton: NSPopUpButton {
    override var acceptsFirstResponder: Bool { true }
    override var needsPanelToBecomeKey: Bool { true }
}

@MainActor private final class ItemDoneButton: NSButton {
    override var acceptsFirstResponder: Bool { true }
    override var needsPanelToBecomeKey: Bool { true }
    override func keyDown(with event: NSEvent) {
        if event.charactersIgnoringModifiers == "\r" { performClick(nil) } else { super.keyDown(with: event) }
    }
}
