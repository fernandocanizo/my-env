import QtQuick
import qs.Commons
import qs.Ui
import "file:/usr/share/omarchy/shell/plugins/panels/weather" as Stock

// Keep the stock panel as the sole owner of weather data and refreshes.
BarWidget {
  id: root
  moduleName: "omarchy.weather"

  property string weatherIcon: panel.item ? panel.item.label : ""
  property string temperature: panel.item && panel.item.reportTempNum !== ""
    ? panel.item.reportTempNum + " " + panel.item.tempUnit : ""
  readonly property bool opened: panel.item ? panel.item.opened : false
  readonly property bool popoutSwitchClosing: panel.item ? panel.item.popoutSwitchClosing : false

  visible: weatherIcon !== ""
  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  function refresh() { if (panel.item) panel.item.refresh() }
  function togglePanel() { if (panel.item) panel.item.toggle() }
  function open() { if (panel.item) panel.item.openFromHotkey() }
  function close() { if (panel.item) panel.item.close() }
  function closeForPopoutSwitch() { if (panel.item) panel.item.closeForPopoutSwitch() }

  Loader {
    id: panel
    visible: false
    sourceComponent: Stock.Panel {
      bar: root.bar
      settings: root.settings
      anchorItem: button
      hostWidget: root
    }
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    hasVisualContent: root.weatherIcon !== ""
    labelVisible: false
    fixedWidth: Style.bar.statusSlot + (reading.visible ? Math.ceil(reading.implicitWidth + contents.spacing) : 0)
    fixedHeight: vertical ? Style.bar.statusSlot : -1

    onPressed: function(button) {
      if (!root.bar) return
      if (button === Qt.RightButton) root.bar.run("omarchy-notification-send \"$(omarchy-weather-status)\"")
      else if (button === Qt.MiddleButton) root.refresh()
      else root.togglePanel()
    }

    Row {
      id: contents
      anchors.centerIn: parent
      spacing: Style.space(4)
      scale: button.pressScale

      OpticalGlyph {
        width: Style.bar.iconCanvas
        height: Style.bar.iconCanvas
        text: root.weatherIcon
        fontFamily: button.fontFamily
        fontSize: Style.bar.iconFont
        paintedSize: Style.bar.iconSize
        color: button.foreground
      }

      Text {
        id: reading
        anchors.verticalCenter: parent.verticalCenter
        visible: !button.vertical && root.temperature !== ""
        textFormat: Text.PlainText
        text: root.temperature
        font.family: button.fontFamily
        font.pixelSize: Style.bar.iconFont
        color: button.foreground
      }
    }
  }
}
