import Cocoa
import AppKit

class OverlayWindow: NSWindow {
    private var blurView: NSVisualEffectView!
    private var maskLayer: CAShapeLayer!
    private var sneakRadius: CGFloat = 150
    private var isSneakEnabled: Bool = true
    private var lastMousePoint: NSPoint?
    private var isCurrentlyHovered: Bool = false

    init(screen: NSScreen) {
        super.init(
            contentRect: screen.frame,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )

        self.isReleasedWhenClosed = false
        self.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.mainMenuWindow)) - 1)
        self.backgroundColor = .clear
        self.isOpaque = false
        self.ignoresMouseEvents = true
        self.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
        self.hasShadow = false

        setupBlurView()
        setupMaskLayer()
        showFullBlur()
    }

    private func setupBlurView() {
        blurView = NSVisualEffectView(frame: NSRect(origin: .zero, size: self.frame.size))
        blurView.material = .hudWindow
        blurView.blendingMode = .behindWindow
        blurView.state = .active
        blurView.autoresizingMask = [.width, .height]
        blurView.wantsLayer = true
        self.contentView?.addSubview(blurView)
    }

    private func setupMaskLayer() {
        maskLayer = CAShapeLayer()
        maskLayer.fillRule = .evenOdd
        // Disable actions for the mask layer to prevent expensive implicit animations
        maskLayer.actions = ["path": NSNull()] 
        blurView.layer?.mask = maskLayer
    }

    private func showFullBlur() {
        let path = CGMutablePath()
        path.addRect(NSRect(origin: .zero, size: self.frame.size))
        maskLayer.path = path
    }

    func updateMask(globalMouseLocation: NSPoint) {
        let bounds = NSRect(origin: .zero, size: self.frame.size)
        
        guard isSneakEnabled else {
            if isCurrentlyHovered {
                isCurrentlyHovered = false
                showFullBlur()
            }
            return
        }

        // Convert global mouse coordinates to local window coordinates
        let localPoint = NSPoint(
            x: globalMouseLocation.x - self.frame.origin.x,
            y: globalMouseLocation.y - self.frame.origin.y
        )

        let isInside = bounds.contains(localPoint)

        if !isInside {
            if isCurrentlyHovered {
                // Mouse just left this screen
                isCurrentlyHovered = false
                lastMousePoint = nil
                showFullBlur()
            }
            return
        }

        // Optimization: Only update if mouse has moved significantly (at least 1 pixel)
        if let last = lastMousePoint, abs(last.x - localPoint.x) < 1 && abs(last.y - localPoint.y) < 1 {
            return
        }

        isCurrentlyHovered = true
        lastMousePoint = localPoint

        // Use CATransaction to disable animations for maximum performance
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        
        let path = CGMutablePath()
        path.addRect(bounds)
        
        let circleRect = CGRect(
            x: localPoint.x - sneakRadius,
            y: localPoint.y - sneakRadius,
            width: sneakRadius * 2,
            height: sneakRadius * 2
        )
        path.addEllipse(in: circleRect)
        maskLayer.path = path
        
        CATransaction.commit()
    }

    func setSneakEnabled(_ enabled: Bool) {
        isSneakEnabled = enabled
        if !enabled { showFullBlur() }
    }

    func setRadius(_ radius: CGFloat) {
        sneakRadius = radius
        lastMousePoint = nil // Force refresh on next move
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var overlayWindows: [OverlayWindow] = []
    private var isEnabled: Bool = false
    private var mouseMonitor: Any?
    private var isSneakModeOn: Bool = true
    private var currentRadius: CGFloat = 150
    private var isProcessing = false

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupStatusItem()
        startMouseMonitoring()
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(screensChanged),
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil
        )
    }

    private func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            button.title = "V"
        }

        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "Enable Privacy Shield", action: #selector(toggleShield), keyEquivalent: "p"))
        menu.addItem(NSMenuItem.separator())
        
        let sneakItem = NSMenuItem(title: "Enable Sneak Mode", action: #selector(toggleSneak), keyEquivalent: "s")
        sneakItem.state = .on
        menu.addItem(sneakItem)

        let radiusMenu = NSMenu()
        let sizes = [("Small", 100), ("Medium", 200), ("Large", 300)]
        for (name, size) in sizes {
            let item = NSMenuItem(title: name, action: #selector(setRadius(_:)), keyEquivalent: "")
            item.representedObject = CGFloat(size)
            if size == 150 || size == 200 { item.state = .on }
            radiusMenu.addItem(item)
        }
        
        let radiusItem = NSMenuItem(title: "Sneak Radius", action: nil, keyEquivalent: "")
        radiusItem.submenu = radiusMenu
        menu.addItem(radiusItem)

        menu.addItem(NSMenuItem.separator())
        menu.addItem(NSMenuItem(title: "Quit Vile", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))

        statusItem.menu = menu
    }

    private func startMouseMonitoring() {
        mouseMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.mouseMoved]) { [weak self] _ in
            self?.updateAllMasks()
        }
    }

    private func updateAllMasks() {
        guard isEnabled && !isProcessing else { return }
        
        isProcessing = true
        let mouseLocation = NSEvent.mouseLocation
        
        for window in overlayWindows {
            window.updateMask(globalMouseLocation: mouseLocation)
        }
        isProcessing = false
    }

    @objc func screensChanged() {
        if isEnabled { createShields() }
    }

    private func createShields() {
        for window in overlayWindows { window.close() }
        overlayWindows.removeAll()

        for screen in NSScreen.screens {
            let window = OverlayWindow(screen: screen)
            window.setSneakEnabled(isSneakModeOn)
            window.setRadius(currentRadius)
            window.orderFrontRegardless()
            overlayWindows.append(window)
        }
        updateAllMasks()
    }

    @objc func toggleShield(_ sender: NSMenuItem) {
        isEnabled.toggle()
        sender.state = isEnabled ? .on : .off
        if isEnabled { createShields() } else {
            for window in overlayWindows { window.close() }
            overlayWindows.removeAll()
        }
    }

    @objc func toggleSneak(_ sender: NSMenuItem) {
        isSneakModeOn.toggle()
        sender.state = isSneakModeOn ? .on : .off
        for window in overlayWindows { window.setSneakEnabled(isSneakModeOn) }
        updateAllMasks()
    }

    @objc func setRadius(_ sender: NSMenuItem) {
        if let radius = sender.representedObject as? CGFloat {
            currentRadius = radius
            for window in overlayWindows { window.setRadius(radius) }
            sender.menu?.items.forEach { $0.state = .off }
            sender.state = .on
            updateAllMasks()
        }
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
