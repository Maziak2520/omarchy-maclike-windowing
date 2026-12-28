import Quickshell
import Quickshell.Hyprland
import QtQuick

// Loads windowing.lua into Hyprland while the plugin is enabled.
Item {
  id: root

  function apply() {
    var path = decodeURIComponent(String(Qt.resolvedUrl("windowing.lua")).replace(/^file:\/\//, ""))
    var quoted = "\"" + path.replace(/\\/g, "\\\\").replace(/"/g, "\\\"") + "\""
    Quickshell.execDetached(["hyprctl", "eval", "dofile(" + quoted + ")"])
  }

  Component.onCompleted: apply()
  // A reload restores the user's own settings.
  Component.onDestruction: Quickshell.execDetached(["hyprctl", "reload"])

  // A config reload drops everything loaded at runtime, so load it again.
  Connections {
    target: Hyprland
    function onRawEvent(event) { if (event.name === "configreloaded") root.apply() }
  }
}
