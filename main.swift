import Cocoa
import IOKit.pwr_mgt

// ===== 設定 =====
// 解除キー: この順番でキーを打つと解除(キーコード指定なので入力モードに関係なく効く)
// 既定は u n l o c k
let unlockSequence: [Int64] = [32, 45, 37, 31, 8, 40]
let unlockHint = "unlock"
// 万一のための自動解除(秒)
let autoUnlockSeconds: TimeInterval = 600
// ================

final class Cleaner: NSObject, NSApplicationDelegate {
    var windows: [NSWindow] = []
    var tap: CFMachPort?
    var progress = 0
    var sleepAssertion: IOPMAssertionID = 0

    func applicationDidFinishLaunching(_ notification: Notification) {
        let opts = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        guard AXIsProcessTrustedWithOptions(opts) else {
            alert("アクセシビリティの許可が必要です",
                  "システム設定 > プライバシーとセキュリティ > アクセシビリティ で KeyCleaner をオンにしてから、もう一度起動してください。")
            NSApp.terminate(nil)
            return
        }
        guard startTap() else {
            alert("キーボードをロックできませんでした", "イベントタップの作成に失敗しました。")
            NSApp.terminate(nil)
            return
        }
        IOPMAssertionCreateWithName(kIOPMAssertionTypeNoDisplaySleep as CFString,
                                    IOPMAssertionLevel(kIOPMAssertionLevelOn),
                                    "KeyCleaner" as CFString, &sleepAssertion)
        blackout()
        Timer.scheduledTimer(withTimeInterval: autoUnlockSeconds, repeats: false) { [weak self] _ in
            self?.unlock()
        }
    }

    // キーボード・マウス・トラックパッド・メディアキーの全イベントを横取りして捨てる
    func startTap() -> Bool {
        let callback: CGEventTapCallBack = { _, type, event, refcon in
            let me = Unmanaged<Cleaner>.fromOpaque(refcon!).takeUnretainedValue()
            if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
                if let t = me.tap { CGEvent.tapEnable(tap: t, enable: true) }
                return Unmanaged.passUnretained(event)
            }
            if type == .keyDown && event.getIntegerValueField(.keyboardEventAutorepeat) == 0 {
                me.handleKey(event.getIntegerValueField(.keyboardEventKeycode))
            }
            return nil
        }
        guard let t = CGEvent.tapCreate(tap: .cgSessionEventTap,
                                        place: .headInsertEventTap,
                                        options: .defaultTap,
                                        eventsOfInterest: CGEventMask(~0 as UInt64),
                                        callback: callback,
                                        userInfo: Unmanaged.passUnretained(self).toOpaque()) else {
            return false
        }
        tap = t
        let src = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, t, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), src, .commonModes)
        CGEvent.tapEnable(tap: t, enable: true)
        return true
    }

    func handleKey(_ code: Int64) {
        if code == unlockSequence[progress] {
            progress += 1
        } else {
            progress = (code == unlockSequence[0]) ? 1 : 0
        }
        if progress == unlockSequence.count { unlock() }
    }

    func blackout() {
        NSApp.setActivationPolicy(.accessory)  // .regular だと他ディスプレイのスペースに出ない
        NSApp.activate(ignoringOtherApps: true)
        NSApp.presentationOptions = [.hideDock, .hideMenuBar, .disableProcessSwitching,
                                     .disableForceQuit, .disableSessionTermination,
                                     .disableHideApplication]
        for screen in NSScreen.screens {
            let w = NSWindow(contentRect: screen.frame, styleMask: .borderless,
                             backing: .buffered, defer: false)
            w.level = NSWindow.Level(rawValue: Int(CGShieldingWindowLevel()))
            w.backgroundColor = .black
            w.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
            w.setFrame(screen.frame, display: true)

            if screen == NSScreen.main {
                let label = NSTextField(labelWithString: "掃除モード中 — 「\(unlockHint)」と打つと解除")
                label.font = .systemFont(ofSize: 18)
                label.textColor = NSColor(white: 1, alpha: 0.35)
                label.sizeToFit()
                label.frame.origin = NSPoint(x: (screen.frame.width - label.frame.width) / 2,
                                             y: (screen.frame.height - label.frame.height) / 2)
                w.contentView?.addSubview(label)
                DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                    NSAnimationContext.runAnimationGroup { ctx in
                        ctx.duration = 1.5
                        label.animator().alphaValue = 0
                    }
                }
            }
            w.makeKeyAndOrderFront(nil)
            w.orderFrontRegardless()
            windows.append(w)
        }
        NSCursor.hide()
    }

    func unlock() {
        if let t = tap {
            CGEvent.tapEnable(tap: t, enable: false)
            CFMachPortInvalidate(t)
            tap = nil
        }
        if sleepAssertion != 0 { IOPMAssertionRelease(sleepAssertion) }
        NSCursor.unhide()
        windows.forEach { $0.orderOut(nil) }
        NSApp.presentationOptions = []
        NSApp.terminate(nil)
    }

    func alert(_ title: String, _ text: String) {
        NSApp.activate(ignoringOtherApps: true)
        let a = NSAlert()
        a.messageText = title
        a.informativeText = text
        a.runModal()
    }
}

let app = NSApplication.shared
let delegate = Cleaner()
app.delegate = delegate
app.run()
