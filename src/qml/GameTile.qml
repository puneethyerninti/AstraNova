// Game grid entry with richer focus visuals and activation hooks (related: FocusVisual.qml, FocusManager.qml).
import QtQuick 2.15
import QtQuick.Controls 2.15
import "."

FocusScope {
    id: root
    width: 220
    height: 160
    focus: focused

    property alias title: titleLabel.text
    property alias subtitle: subtitleLabel.text
    property bool selected: false
    property bool focused: false

    signal activated()
    signal tileActivated()

    onActivated: tileActivated()

    Rectangle {
        id: card
        anchors.fill: parent
        radius: 12
        color: root.selected ? Qt.rgba(0.2, 0.5, 0.9, 0.9) : Qt.rgba(0.15, 0.18, 0.24, 0.9)
        border.color: root.focused ? "#7BC6FF" : "#202633"
        border.width: 2
        scale: root.focused ? 1.06 : 1.0

        Behavior on scale {
            NumberAnimation { duration: 120; easing.type: Easing.OutQuad }
        }

        Column {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 8

            Image {
                id: artwork
                width: parent.width
                height: 90
                fillMode: Image.PreserveAspectFit
                source: "qrc:/AstraNova/assets/icons/game_placeholder.png"
                sourceSize.width: 128
                sourceSize.height: 128
                smooth: true
            }

            Label {
                id: titleLabel
                font.pointSize: 12
                color: "white"
                wrapMode: Label.WordWrap
            }

            Label {
                id: subtitleLabel
                font.pointSize: 10
                color: "#B0BEC5"
                wrapMode: Label.WordWrap
            }
        }

        FocusVisual {
            anchors.fill: parent
            visible: root.focused
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onClicked: root.activated()
            onEntered: root.forceActiveFocus()
        }
    }

    Keys.onPressed: {
        if (event.isAutoRepeat)
            return
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
            root.activated()
            event.accepted = true
        }
    }

    function activate() {
        activated()
    }
}
