// Root QML scene graph for the AstraNova launcher shell.
import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

ApplicationWindow {
    id: window
    width: 1280
    height: 720
    visible: true
    title: "AstraNova"
    color: "#0D1118"
    flags: Qt.Window | Qt.FramelessWindowHint
    property string currentPage: "home"

    QtObject {
        id: focusManager
        function handleButton(button) {
            if (window.currentPage === "home") {
                switch (button) {
                case "DPAD_LEFT": homePage.moveFocus(-1, 0); break;
                case "DPAD_RIGHT": homePage.moveFocus(1, 0); break;
                case "DPAD_UP": homePage.moveFocus(0, -1); break;
                case "DPAD_DOWN": homePage.moveFocus(0, 1); break;
                case "A": homePage.activateCurrent(); break;
                default: break;
                }
            }

            if (button === "START") {
                App.launchGame("/usr/bin/xdg-open");
            }
        }

        function handleKey(key) {
            switch (key) {
            case Qt.Key_Left: homePage.moveFocus(-1, 0); return true;
            case Qt.Key_Right: homePage.moveFocus(1, 0); return true;
            case Qt.Key_Up: homePage.moveFocus(0, -1); return true;
            case Qt.Key_Down: homePage.moveFocus(0, 1); return true;
            case Qt.Key_Return:
            case Qt.Key_Enter: homePage.activateCurrent(); return true;
            default: return false;
            }
        }
    }

    Connections {
        target: controller
        function onButtonPressed(button) {
            focusManager.handleButton(button)
        }
    }

    Keys.onPressed: {
        if (focusManager.handleKey(event.key)) {
            event.accepted = true
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 18

        Rectangle {
            id: sidebar
            Layout.preferredWidth: 220
            Layout.fillHeight: true
            radius: 16
            color: "#141B24"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 20
                spacing: 18

                Label {
                    text: "ASTRANOVA"
                    font.pointSize: 22
                    color: "white"
                    Layout.alignment: Qt.AlignHCenter
                }

                Repeater {
                    model: [
                        { label: "Home", page: "home" },
                        { label: "Settings", page: "settings" }
                    ]
                    delegate: Button {
                        required property var modelData
                        Layout.fillWidth: true
                        text: modelData.label
                        highlighted: window.currentPage === modelData.page
                        onClicked: window.currentPage = modelData.page
                    }
                }

                Item { Layout.fillHeight: true }

                Label {
                    text: "Controller ready"
                    color: "#90A4AE"
                    font.pointSize: 10
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 16
            color: "#121820"

            StackLayout {
                id: pages
                anchors.fill: parent
                anchors.margins: 16
                currentIndex: window.currentPage === "home" ? 0 : 1

                HomePage {
                    id: homePage
                }

                Settings {
                    id: settingsPage
                }
            }
        }
    }

    Component.onCompleted: forceActiveFocus()
}
