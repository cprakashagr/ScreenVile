import Cocoa
import AppKit
import QuartzCore

class OverlayWindow: NSWindow {
    private var blurView: NSVisualEffectView!
    private var maskContainerLayer: CALayer!
    private var holeLayer: CAShapeLayer!
    private var sneakRadius: CGFloat = 150
    private var isSneakEnabled: Bool = true

    init(screen: NSScreen) {
        super.init(
            contentRect: screen.frame,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )

        self.isReleasedWhenClosed = false
        // Level ensures it stays above windows but allows Menu Bar to show
        self.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.mainMenuWindow)) - 1)
        self.backgroundColor = .clear
        self.isOpaque = false
        self.ignoresMouseEvents = true
        self.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
        self.hasShadow = false

        setupBlurView()
        setupMasking()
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

    private func setupMasking() {
        // 1. Create a container layer to act as the mask
        maskContainerLayer = CALayer()
        maskContainerLayer.frame = blurView.bounds
        maskContainerLayer.backgroundColor = NSColor.black.cgColor // Full opaque = full blur
        
        // 2. Create the "Hole" layer
        holeLayer = CAShapeLayer()
        let path = CGMutablePath()
        path.addEllipse(in: CGRect(x: -sneakRadius, y: -sneakRadius, width: sneakRadius * 2, height: sneakRadius * 2))
        holeLayer.path = path
        holeLayer.fillColor = NSColor.black.cgColor
        
        // 3. Use "destOut" (Destination Out) to subtract the hole from the container's alpha
        // In a mask, this creates a transparent hole in an opaque layer.
        holeLayer.compositingFilter = "destOut"
        
        maskContainerLayer.addSublayer(holeLayer)
        blurView.layer?.mask = maskContainerLayer
    }

    func updateMask(globalMouseLocation: NSPoint) {
        let localPoint = NSPoint(
            x: globalMouseLocation.x - self.frame.origin.x,
            y: globalMouseLocation.y - self.frame.origin.y
        )

        let isInside = self.contentView!.bounds.contains(localPoint)

        // Ultra-fast layer position update
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        if isInside && isSneakEnabled {
            holeLayer.isHidden = false
            holeLayer.position = localPoint
        } else {
            holeLayer.isHidden = true
        }
        CATransaction.commit()
    }

    func setSneakEnabled(_ enabled: Bool) {
        isSneakEnabled = enabled
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        holeLayer.isHidden = !enabled
        CATransaction.commit()
    }

    func setRadius(_ radius: CGFloat) {
        sneakRadius = radius
        let path = CGMutablePath()
        path.addEllipse(in: CGRect(x: -radius, y: -radius, width: radius * 2, height: radius * 2))
        
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        holeLayer.path = path
        CATransaction.commit()
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var overlayWindows: [OverlayWindow] = []
    private var isEnabled: Bool = false
    private var mouseMonitor: Any?
    private var isSneakModeOn: Bool = true
    private var currentRadius: CGFloat = 150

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
            if size == 200 { item.state = .on }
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
        // High-frequency global mouse monitoring
        mouseMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.mouseMoved]) { [weak self] _ in
            self?.updateAllMasks()
        }
    }

    private func updateAllMasks() {
        guard isEnabled else { return }
        let mouseLocation = NSEvent.mouseLocation
        for window in overlayWindows {
            window.updateMask(globalMouseLocation: mouseLocation)
        }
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
