import Cocoa

let args = CommandLine.arguments

func envDouble(_ key: String, _ fallback: Double) -> Double {
    guard let raw = ProcessInfo.processInfo.environment[key], let val = Double(raw) else { return fallback }
    return val
}

func envColor() -> NSColor {
    let raw = ProcessInfo.processInfo.environment["GOLDENEYE_COLOR"] ?? "red"
    switch raw.lowercased() {
    case "red":    return NSColor(red: 0.7, green: 0.0, blue: 0.0, alpha: 1.0)
    case "green":  return NSColor(red: 0.0, green: 0.6, blue: 0.0, alpha: 1.0)
    case "blue":   return NSColor(red: 0.0, green: 0.2, blue: 0.7, alpha: 1.0)
    case "gold":   return NSColor(red: 0.85, green: 0.65, blue: 0.0, alpha: 1.0)
    case "purple": return NSColor(red: 0.5, green: 0.0, blue: 0.6, alpha: 1.0)
    case "white":  return NSColor.white
    default:
        if raw.hasPrefix("#"), raw.count == 7 {
            let hex = String(raw.dropFirst())
            if let rgb = UInt32(hex, radix: 16) {
                let r = CGFloat((rgb >> 16) & 0xff) / 255.0
                let g = CGFloat((rgb >> 8) & 0xff) / 255.0
                let b = CGFloat(rgb & 0xff) / 255.0
                return NSColor(red: r, green: g, blue: b, alpha: 1.0)
            }
        }
        return NSColor(red: 0.7, green: 0.0, blue: 0.0, alpha: 1.0)
    }
}

let duration = max(0.05, min(5.0, envDouble("GOLDENEYE_DURATION", 0.7)))
let opacity = max(0.05, min(1.0, envDouble("GOLDENEYE_OPACITY", 0.45)))
let color = envColor()

let screens = NSScreen.screens
guard !screens.isEmpty else { exit(0) }

let app = NSApplication.shared
app.setActivationPolicy(.prohibited)

var windows: [NSWindow] = []
for screen in screens {
    let window = NSWindow(contentRect: screen.frame, styleMask: .borderless, backing: .buffered, defer: false)
    window.level = .screenSaver
    window.backgroundColor = color
    window.isOpaque = false
    window.alphaValue = opacity
    window.ignoresMouseEvents = true
    window.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
    window.orderFrontRegardless()
    windows.append(window)
}

NSAnimationContext.runAnimationGroup({ context in
    context.duration = duration
    for window in windows {
        window.animator().alphaValue = 0.0
    }
}, completionHandler: {
    for window in windows {
        window.close()
    }
    app.terminate(nil)
})

app.run()
