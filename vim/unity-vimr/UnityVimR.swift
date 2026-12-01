// UnityVimR.app: Unity's External Script Editor. Unity starts it with args (a script's double click: External Script
// Editor Args) or with an open-documents event and no args (a Console log); both go to open.lua as its args.
// Logs what it got: log show --last 10m --predicate 'process == "UnityVimR" AND eventMessage CONTAINS ": "'
// Build: swiftc -O -o UnityVimR.app/Contents/MacOS/UnityVimR UnityVimR.swift
import AppKit
import os

let log = Logger()

final class Delegate: NSObject, NSApplicationDelegate {
  var files: [String] = []
  func application(_ app: NSApplication, open urls: [URL]) {
    log.notice("open event: \(NSAppleEventManager.shared().currentAppleEvent?.description ?? "", privacy: .public)")
    files += urls.map(\.path)
  }
  // shortcut: an open event after launch (only while open.lua's error alert is up) is dropped; handle it if that matters
  func applicationDidFinishLaunching(_ n: Notification) {
    // a launch with documents gets them before this; -psn_: LaunchServices' process serial number
    let args = CommandLine.arguments.dropFirst().filter { !$0.hasPrefix("-psn_") } + files
    log.notice("args: \(args, privacy: .public)")
    let p = Process()
    p.executableURL = URL(fileURLWithPath: "/opt/homebrew/bin/nvim")
    p.arguments = ["-l", Bundle.main.bundleURL.deletingLastPathComponent().appendingPathComponent("open.lua").path] + args
    do { try p.run(); p.waitUntilExit() } catch { log.error("nvim: \(error, privacy: .public)") }
    NSApp.terminate(nil)
  }
}

let delegate = Delegate()
NSApplication.shared.delegate = delegate
NSApplication.shared.run()
