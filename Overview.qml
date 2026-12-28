import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick
import qs.Commons
import qs.Commons as Commons

Item {
  id: root

  property var shell: null
  property var manifest: null
  property bool opened: false
  property var windows: []
  property int selected: 0

  Commons.Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  function collect() {
    var monitor = Hyprland.focusedMonitor
    var workspace = monitor ? monitor.activeWorkspace : null
    var all = Hyprland.toplevels.values
    var out = []
    for (var i = 0; i < all.length; i++) {
      var t = all[i]
      if (workspace && t.workspace && t.workspace.id === workspace.id && t.wayland) out.push(t)
    }
    root.windows = out
    root.selected = Math.max(0, Math.min(root.selected, out.length - 1))
  }

  function open(payloadJson) {
    Hyprland.refreshToplevels()
    root.selected = 0
    root.collect()
    root.opened = true
    settle.restart()
  }

  function close() { root.opened = false }

  function dismiss() {
    root.opened = false
    if (root.shell && typeof root.shell.hide === "function") root.shell.hide("maziak.maclike-windowing")
  }

  function pick(index) {
    var t = root.windows[index]
    root.dismiss()
    if (!t) return
    var address = String(t.address || "")
    if (address.indexOf("0x") !== 0) address = "0x" + address
    if (!/^0x[0-9a-f]+$/i.test(address)) { t.wayland.activate(); return }
    Hyprland.dispatch("hl.dsp.focus({ window = \"address:" + address + "\" })")
    Hyprland.dispatch("hl.dsp.window.alter_zorder({ mode = \"top\", window = \"address:" + address + "\" })")
  }

  // Sizes arrive shortly after the refresh.
  Timer { id: settle; interval: 80; onTriggered: root.collect() }

  PanelWindow {
    id: panel
    visible: root.opened
    screen: {
      var name = Hyprland.focusedMonitor ? Hyprland.focusedMonitor.name : ""
      for (var i = 0; i < Quickshell.screens.length; i++)
        if (Quickshell.screens[i].name === name) return Quickshell.screens[i]
      return Quickshell.screens[0]
    }
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "maclike-overview"
    WlrLayershell.keyboardFocus: root.opened ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    Rectangle {
      anchors.fill: parent
      color: Qt.alpha(Commons.Color.menu.background, 0.88)
      focus: true

      Keys.onPressed: function(event) {
        var n = root.windows.length
        if (event.key === Qt.Key_Escape) root.dismiss()
        else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) root.pick(root.selected)
        else if (n && (event.key === Qt.Key_Right || event.key === Qt.Key_Tab)) root.selected = (root.selected + 1) % n
        else if (n && event.key === Qt.Key_Left) root.selected = (root.selected - 1 + n) % n
        else if (n && event.key === Qt.Key_Down) root.selected = Math.min(n - 1, root.selected + grid.columns)
        else if (n && event.key === Qt.Key_Up) root.selected = Math.max(0, root.selected - grid.columns)
        else return
        event.accepted = true
      }

      MouseArea { anchors.fill: parent; onClicked: root.dismiss() }

      Text {
        anchors.centerIn: parent
        visible: root.windows.length === 0
        textFormat: Text.PlainText
        text: strings.t("empty")
        color: Commons.Color.menu.text
        font.family: Style.font.family
        font.pixelSize: Style.font.title
      }

      Grid {
        id: grid
        anchors.centerIn: parent
        readonly property int count: Math.max(1, root.windows.length)
        readonly property real cellWidth: (parent.width * 0.92 - spacing * (columns - 1)) / columns
        readonly property real cellHeight: (parent.height * 0.86 - spacing * (rows - 1)) / rows
        columns: Math.ceil(Math.sqrt(count))
        rows: Math.ceil(count / columns)
        spacing: Style.space(24)

        Repeater {
          model: root.opened ? root.windows : []

          delegate: Item {
            id: cell
            required property var modelData
            required property int index
            width: grid.cellWidth
            height: grid.cellHeight

            readonly property var size: modelData.lastIpcObject && modelData.lastIpcObject.size ? modelData.lastIpcObject.size : [16, 10]
            readonly property real labelHeight: Style.font.body + Style.space(14)
            readonly property real fit: Math.min(width / Math.max(1, size[0]), (height - labelHeight) / Math.max(1, size[1]), 1)

            Column {
              anchors.centerIn: parent
              spacing: Style.space(6)

              Rectangle {
                width: cell.size[0] * cell.fit
                height: cell.size[1] * cell.fit
                color: Commons.Color.menu.background
                border.width: root.selected === cell.index ? Style.space(3) : 1
                border.color: root.selected === cell.index ? Commons.Color.menu.selectedText : Commons.Color.menu.border

                ScreencopyView {
                  anchors.fill: parent
                  anchors.margins: parent.border.width
                  captureSource: cell.modelData.wayland
                  live: true
                }

                MouseArea {
                  anchors.fill: parent
                  hoverEnabled: true
                  cursorShape: Qt.PointingHandCursor
                  onEntered: root.selected = cell.index
                  onClicked: root.pick(cell.index)
                }
              }

              Text {
                width: cell.size[0] * cell.fit
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                textFormat: Text.PlainText
                text: cell.modelData.title
                color: Commons.Color.menu.text
                font.family: Style.font.family
                font.pixelSize: Style.font.body
              }
            }
          }
        }
      }
    }
  }
}
