import AppKit
import Combine
import SwiftUI

/// The disk representation contains positions and identities, never text or editing history.
@MainActor final class WorkspaceInteraction {
    struct Selection: Codable, Equatable {
        let location: Int
        let length: Int

        init(_ range: NSRange) {
            location = range.location
            length = range.length
        }

        func within(_ length: Int) -> NSRange {
            let start = min(max(0, location), length)
            return NSRange(location: start, length: min(max(0, self.length), length - start))
        }
    }

    struct Position: Codable, Equatable {
        var focus: String?
        var selections: [String: Selection] = [:]
        var scroll: Double?
    }

    let defaults: UserDefaults
    private var active: Destination?
    private var pending: Destination?
    private var position = Position()
    private weak var window: NSWindow?
    private var observation: AnyCancellable?

    init(defaults: UserDefaults) { self.defaults = defaults }

    static func loadPosition(_ key: String, from defaults: UserDefaults) -> Position {
        defaults.data(forKey: key).flatMap { try? JSONDecoder().decode(Position.self, from: $0) } ?? Position()
    }

    static func savePosition(_ position: Position, key: String, in defaults: UserDefaults) {
        if let encoded = try? JSONEncoder().encode(position) { defaults.set(encoded, forKey: key) }
    }

    static func offset(in scroll: NSScrollView) -> Double? {
        guard let document = scroll.documentView else { return nil }
        let clip = scroll.contentView.bounds
        return max(0, document.isFlipped ? clip.minY - document.bounds.minY : document.bounds.maxY - clip.maxY)
    }

    static func restoreOffset(_ offset: Double, in scroll: NSScrollView) {
        guard let document = scroll.documentView else { return }
        if let editor = document as? NSTextView, let container = editor.textContainer {
            editor.layoutManager?.ensureLayout(for: container)
        }
        let clip = scroll.contentView
        let y = min(max(0, offset), max(0, document.bounds.height - clip.bounds.height))
        let origin = document.isFlipped ? document.bounds.minY + y : document.bounds.maxY - clip.bounds.height - y
        clip.scroll(to: NSPoint(x: clip.bounds.minX, y: origin))
        scroll.reflectScrolledClipView(clip)
    }

    func attach(to window: NSWindow) {
        guard self.window !== window else { return }
        self.window = window
        let center = NotificationCenter.default
        observation = center.publisher(for: NSWindow.didUpdateNotification)
            .merge(with: center.publisher(for: NSWindow.willCloseNotification))
            .merge(with: center.publisher(for: NSWindow.didEndSheetNotification))
            .sink { [weak self, weak window] notification in
                guard let self, let window, notification.object as? NSWindow === window else { return }
                if notification.name == NSWindow.didEndSheetNotification {
                    DispatchQueue.main.async { [weak self, weak window] in
                        if let self, let window, let pending = self.pending { self.restore(pending, in: window) }
                    }
                } else {
                    self.capture()
                }
            }
    }

    func suspend() {
        capture()
        active = nil
        pending = nil
    }

    func capture() {
        guard let destination = active, let window, let root = window.contentView, !root.isHiddenOrHasHiddenAncestor else { return }
        if destination == .settings {
            SettingsFocusRestoration.capture(in: root)
            return
        }
        let controls = visibleViews(in: root)
        let previous = position
        if let responder = window.firstResponder,
            let control = controls.first(where: { $0 === responder || ($0 as? NSControl)?.currentEditor() === responder }),
            let id = focusID(control), destination.ownsFocus(id)
        {
            position.focus = id
            if let text = (control as? NSControl)?.currentEditor() as? NSTextView {
                position.selections[id] = Selection(text.selectedRange())
            }
        }
        if case .note = destination, let editor = controls.first(where: { $0 is NoteEditorTextView }) as? NSTextView {
            position.selections["note-editor"] = Selection(editor.selectedRange())
        }
        if let scroll = scrollView(for: destination, in: controls) { position.scroll = Self.offset(in: scroll) }
        if position != previous { Self.savePosition(position, key: destination.interactionKey, in: defaults) }
    }

    func restore(_ destination: Destination, in window: NSWindow) {
        if self.window !== window { active = nil }
        guard active != destination else { return }
        attach(to: window)
        pending = destination
        guard let root = window.contentView, window.attachedSheet == nil else { return }
        root.layoutSubtreeIfNeeded()
        let controls = visibleViews(in: root)
        if let noteID = destination.noteID, !controls.contains(where: { $0.identifier?.rawValue == "note-screen-" + noteID.uuidString }) {
            return
        }
        guard let initial = controls.first(where: { $0.identifier?.rawValue == destination.initialControl }) else { return }
        position = Self.loadPosition(destination.interactionKey, from: defaults)
        if case .note = destination, let editor = controls.first(where: { $0 is NoteEditorTextView }) as? NSTextView,
            let selection = position.selections["note-editor"]
        {
            editor.setSelectedRange(selection.within(editor.string.utf16.count))
        }
        let restoredSettings = destination == .settings && SettingsFocusRestoration.restore(in: root)
        if !restoredSettings {
            let saved = position.focus.flatMap { id in
                controls.first { focusID($0) == id && ($0 as? NSControl)?.isEnabled != false }
            }
            let fallback = destination == .help ? controls.first { $0 is WorkspaceKeyboardBridge.ContentAnchor } : initial
            if let control = saved ?? fallback {
                window.makeFirstResponder(control)
                if let text = (control as? NSControl)?.currentEditor() as? NSTextView, let id = focusID(control),
                    let selection = position.selections[id]
                {
                    text.setSelectedRange(selection.within(text.string.utf16.count))
                }
            }
        }
        if let offset = position.scroll, let scroll = scrollView(for: destination, in: controls) {
            Self.restoreOffset(offset, in: scroll)
        }
        active = destination
        pending = nil
    }

    private func visibleViews(in view: NSView) -> [NSView] {
        guard !view.isHidden else { return [] }
        return [view] + view.subviews.flatMap { visibleViews(in: $0) }
    }

    private func focusID(_ view: NSView) -> String? {
        (view as? KeyboardActionButton)?.restorationID ?? view.identifier?.rawValue
    }

    private func scrollView(for destination: Destination, in views: [NSView]) -> NSScrollView? {
        if case .note = destination {
            return views.first(where: { $0 is NoteEditorTextView })?.enclosingScrollView
        }
        return views.lazy.compactMap { $0 as? WorkspaceScrollAnchor.Anchor }.first { $0.destination == destination }?.enclosingScrollView
    }
}

/// Marks the main scroll view without relying on SwiftUI's native wrapper hierarchy.
struct WorkspaceScrollAnchor: NSViewRepresentable {
    let destination: Destination
    func makeNSView(context: Context) -> Anchor { Anchor(destination) }
    func updateNSView(_ view: Anchor, context: Context) {}

    final class Anchor: NSView {
        let destination: Destination
        init(_ destination: Destination) {
            self.destination = destination
            super.init(frame: .zero)
        }
        required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
    }
}
