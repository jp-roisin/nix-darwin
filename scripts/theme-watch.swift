// theme-watch: runs its arguments once at start, then again every time macOS
// switches dark/light. Listens for the appearance notification instead of
// watching .GlobalPreferences.plist, which cfprefsd flushes to disk lazily
// (seconds to minutes after the toggle).
// Usage: theme-watch /bin/bash -c "switcher1; switcher2"
import Foundation

let command = Array(CommandLine.arguments.dropFirst())

func runCommand() {
  let p = Process()
  p.executableURL = URL(fileURLWithPath: command[0])
  p.arguments = Array(command.dropFirst())
  try? p.run()
}

DistributedNotificationCenter.default().addObserver(
  forName: .init("AppleInterfaceThemeChangedNotification"), object: nil, queue: .main
) { _ in runCommand() }
runCommand()
RunLoop.main.run()
