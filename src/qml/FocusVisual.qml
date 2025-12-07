// Shared glow/shadow accent for focused tiles (related: GameTile.qml, FocusManager.qml).
import QtQuick 2.15
import Qt5Compat.GraphicalEffects 1.15

Item {
    id: root
    property color glowColor: "#7BC6FF"
    property real cornerRadius: 14
    property real shadowRadius: 24

    visible: false
    Rectangle {
        id: outline
        anchors.fill: parent
        radius: root.cornerRadius
        color: "transparent"
        border.width: 3
        border.color: root.glowColor
        opacity: root.visible ? 1.0 : 0.0
        scale: 1.02
    }

    DropShadow {
        anchors.fill: outline
        source: outline
        radius: root.shadowRadius
        samples: 25
        horizontalOffset: 0
        verticalOffset: 4
        color: Qt.rgba(0.48, 0.8, 1.0, 0.55)
        visible: root.visible
    }
}
