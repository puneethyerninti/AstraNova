// Reusable visual for a launcher tile with thumbnail + caption.
import QtQuick 2.15
import QtQuick.Controls 2.15

Item {
    id: root
    width: 220
    height: 160

    property alias title: titleLabel.text
    property alias subtitle: subtitleLabel.text
    property bool selected: false

    signal tileActivated()

    Rectangle {
        id: card
        anchors.fill: parent
        radius: 12
        color: root.selected ? Qt.rgba(0.2, 0.5, 0.9, 0.9) : Qt.rgba(0.15, 0.18, 0.24, 0.9)
        border.color: root.selected ? "#80D8FF" : "#202633"
        border.width: 2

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

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onClicked: root.tileActivated()
            onEntered: card.scale = 1.02
            onExited: card.scale = 1.0
        }
    }

    function activate() {
        tileActivated()
    }
}
