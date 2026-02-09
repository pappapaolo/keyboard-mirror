import AppKit

class SnapOverlayWindow: NSWindow {
    private let snapView = SnapView()

    init() {
        super.init(
            contentRect: .zero,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        self.isOpaque = false
        self.backgroundColor = .clear
        self.ignoresMouseEvents = true
        self.level = .floating
        self.contentView = snapView
    }

    func show(verticalX: CGFloat?, horizontalY: CGFloat?, on screen: NSScreen) {
        if self.frame != screen.frame {
            self.setFrame(screen.frame, display: false)
        }
        
        snapView.verticalX = verticalX
        snapView.horizontalY = horizontalY
        snapView.needsDisplay = true
        
        // Only order front if we have something to show
        if verticalX != nil || horizontalY != nil {
            self.orderFront(nil)
        } else {
            self.orderOut(nil)
        }
    }

    func hide() {
        self.orderOut(nil)
    }
}

class SnapView: NSView {
    var verticalX: CGFloat?
    var horizontalY: CGFloat?

    override func draw(_ dirtyRect: NSRect) {
        guard let context = NSGraphicsContext.current?.cgContext else { return }
        
        context.setStrokeColor(NSColor.systemGray.withAlphaComponent(0.8).cgColor)
        context.setLineWidth(1.0)
        context.setLineDash(phase: 0, lengths: [4, 4])

        if let x = verticalX {
            context.move(to: CGPoint(x: x, y: 0))
            context.addLine(to: CGPoint(x: x, y: bounds.height))
        }

        if let y = horizontalY {
            context.move(to: CGPoint(x: 0, y: y))
            context.addLine(to: CGPoint(x: bounds.width, y: y))
        }

        context.strokePath()
    }
}
