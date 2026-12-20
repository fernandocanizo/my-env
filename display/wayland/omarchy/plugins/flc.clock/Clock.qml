import QtQuick
import "file:/usr/share/omarchy/shell/plugins/panels/clock" as Stock

// Reuse Omarchy's clock, seconds timer, and calendar without copying them.
Stock.BarWidget {
  readonly property var argentineLocale: Qt.locale("es_AR")

  function formatted(date) {
    return date.toLocaleString(argentineLocale, vertical ? activeFormat : "dddd yyyy-MM-dd HH:mm:ss")
  }

  // Both right-click and the stock cycleFormat IPC call route through this.
  function cycleFormat() {}
}
