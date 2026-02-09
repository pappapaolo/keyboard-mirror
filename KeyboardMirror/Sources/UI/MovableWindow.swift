import AppKit

class MovableWindow: NSWindow {
    private var initialMouseLocation: NSPoint?
    private var initialWindowOrigin: NSPoint?
    private let snapOverlay = SnapOverlayWindow()
    private let snapThreshold: CGFloat = 20.0
    
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }

    override init(contentRect: NSRect, styleMask style: NSWindow.StyleMask, backing backingStoreType: NSWindow.BackingStoreType, defer flag: Bool) {
        super.init(contentRect: contentRect, styleMask: style, backing: backingStoreType, defer: flag)
        self.isMovableByWindowBackground = false // We handle dragging manually
    }
    
    override func keyDown(with event: NSEvent) {
        // Handle Cmd+Q explicitly since we are blocking standard processing
        if event.keyCode == 12 && event.modifierFlags.contains(.command) {
            NSApp.terminate(nil)
            return
        }
        // Swallow all other events to prevent system beep
    }
    
    override func mouseDown(with event: NSEvent) {
        initialMouseLocation = NSEvent.mouseLocation // Screen coordinates
        initialWindowOrigin = self.frame.origin
    }
    
    override func mouseDragged(with event: NSEvent) {
        guard let startMouse = initialMouseLocation,
              let startOrigin = initialWindowOrigin,
              let screen = self.screen else {
            return
        }
        
        let currentMouse = NSEvent.mouseLocation
        let deltaX = currentMouse.x - startMouse.x
        let deltaY = currentMouse.y - startMouse.y
        
        var newOrigin = NSPoint(x: startOrigin.x + deltaX, y: startOrigin.y + deltaY)
        let frameSize = self.frame.size
        
        // --- Snapping Logic ---
        
        var verticalSnapLine: CGFloat? = nil
        var horizontalSnapLine: CGFloat? = nil
        
        // 1. Horizontal Snapping (X axis)
        // Targets: Screen Center, Screen Left, Screen Right
        let screenFrame = screen.visibleFrame
        let centerX = screenFrame.midX
        let leftX = screenFrame.minX
        let rightX = screenFrame.maxX
        
        let windowCenterX = newOrigin.x + frameSize.width / 2.0
        
        // Snap Center to Screen Center
        if abs(windowCenterX - centerX) < snapThreshold {
            newOrigin.x = centerX - frameSize.width / 2.0
            verticalSnapLine = centerX
        }
        // Snap Left to Screen Left
        else if abs(newOrigin.x - leftX) < snapThreshold {
            newOrigin.x = leftX
            verticalSnapLine = leftX
        }
        // Snap Right to Screen Right
        else if abs(newOrigin.x + frameSize.width - rightX) < snapThreshold {
            newOrigin.x = rightX - frameSize.width
            verticalSnapLine = rightX
        }
        
        // 2. Vertical Snapping (Y axis) - Optional, but Raycast does it?
        // Raycast snaps to top (sometimes). Let's do Center and Top/Bottom (maybe).
        // Standard "Center" of screen is good.
        let centerY = screenFrame.midY
        let topY = screenFrame.maxY
        let _ = screenFrame.minY // Usually unused for menubar apps but helpful
        
        let windowCenterY = newOrigin.y + frameSize.height / 2.0
        
        // Snap Center to Screen Center
        if abs(windowCenterY - centerY) < snapThreshold {
             newOrigin.y = centerY - frameSize.height / 2.0
             horizontalSnapLine = centerY
        }
        // Snap Top to Screen Top (minus menu bar usually)
        else if abs(newOrigin.y + frameSize.height - topY) < snapThreshold {
            newOrigin.y = topY - frameSize.height
            horizontalSnapLine = topY
        }
        
        self.setFrameOrigin(newOrigin)
        
        // Update Overlay
        if verticalSnapLine != nil || horizontalSnapLine != nil {
            // Convert screen coordinates if necessary? 
            // Our overlay covers the screen, so screen coordinates are fine.
            // Note: NSView draws from bottom-left (0,0). Screen coords are also bottom-left.
            // But we need to make sure the overlay is on the correct screen?
            // For now assume single screen or current screen.
            snapOverlay.show(verticalX: verticalSnapLine, horizontalY: horizontalSnapLine, on: screen)
        } else {
            snapOverlay.hide()
        }
    }
    
    override func mouseUp(with event: NSEvent) {
        snapOverlay.hide()
        initialMouseLocation = nil
        initialWindowOrigin = nil
    }
}
