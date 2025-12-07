// Basic placeholder settings card.
import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Item {
    id: root

    ColumnLayout {
        anchors.centerIn: parent
        spacing: 16

        Label {
            text: "Settings"
            font.pointSize: 24
            color: "white"
        }

        Label {
            text: "Add runtime toggles, network settings, accessibility options, etc."
            color: "#CFD8DC"
            width: 480
            wrapMode: Label.WordWrap
        }

        Button {
            text: "Check for Updates"
            onClicked: console.log("TODO: implement updater")
        }
    }
}
