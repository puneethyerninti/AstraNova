// Root launcher shell with focus-managed navigation (related: FocusManager.qml, HomePage.qml).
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

    property var sidebarState: ({ lastIndex: 0 })
    property string pendingNavAction: ""

    FocusManager {
        id: focusManager
    }

    ListModel {
        id: sidebarModel
        ListElement { label: "Home"; page: "home" }
        ListElement { label: "Settings"; page: "settings" }
    }

    Timer {
        id: navDebounce
        interval: 60
        repeat: false
        onTriggered: {
            if (window.pendingNavAction.length) {
                const action = window.pendingNavAction
                window.pendingNavAction = ""
                window.runNav(action)
                navDebounce.start()
            }
        }
    }

    function requestNav(action) {
        if (!action || !action.length)
            return
        if (navDebounce.running) {
            pendingNavAction = action
            return
        }
        runNav(action)
        navDebounce.start()
    }

    function runNav(action) {
        switch (action) {
        case "left": focusManager.moveLeft(); break;
        case "right": focusManager.moveRight(); break;
        case "up": focusManager.moveUp(); break;
        case "down": focusManager.moveDown(); break;
        case "accept": focusManager.accept(); break;
        case "cancel": focusManager.cancel(); break;
        default: break;
        }
    }

    Connections {
        target: controller
        function onButtonPressed(button) {
            switch (button) {
            case "button_a":
            case "start":
                window.requestNav("accept")
                break
            case "button_b":
            case "select":
                window.requestNav("cancel")
                break
            default:
                break
            }
        }
        function onDpadPressed(direction) {
            switch (direction) {
            case "dpad_left": window.requestNav("left"); break
            case "dpad_right": window.requestNav("right"); break
            case "dpad_up": window.requestNav("up"); break
            case "dpad_down": window.requestNav("down"); break
            default: break
            }
        }
    }

    Keys.onPressed: {
        if (event.isAutoRepeat)
            return
        switch (event.key) {
        case Qt.Key_Left: window.requestNav("left"); event.accepted = true; break
        case Qt.Key_Right: window.requestNav("right"); event.accepted = true; break
        case Qt.Key_Up: window.requestNav("up"); event.accepted = true; break
        case Qt.Key_Down: window.requestNav("down"); event.accepted = true; break
        case Qt.Key_Return:
        case Qt.Key_Enter:
            window.requestNav("accept"); event.accepted = true; break
        case Qt.Key_Escape:
            window.requestNav("cancel"); event.accepted = true; break
        default:
            break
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
                    id: sidebarRepeater
                    model: sidebarModel
                    delegate: Rectangle {
                        required property var modelData
                        width: parent.width
                        height: 48
                        radius: 10
                        color: isFocused ? "#1F2A3A" : "transparent"
                        border.width: isFocused ? 2 : 0
                        border.color: "#5DADE2"
                        Layout.fillWidth: true
                        property bool isFocused: focusManager.getCurrentSection() === "sidebar" && focusManager.getCurrentIndex() === index

                        Label {
                            anchors.centerIn: parent
                            text: modelData.label
                            color: isFocused ? "white" : "#B0BEC5"
                            font.pointSize: 14
                        }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            onEntered: focusManager.setFocus("sidebar", index)
                            onClicked: activateEntry()
                        }

                        function activateEntry() {
                            focusManager.setFocus("sidebar", index)
                            window.currentPage = modelData.page
                            if (modelData.page === "home" && homePage.itemCount > 0) {
                                focusManager.setFocus("grid", Math.max(0, homePage.currentIndex))
                            }
                        }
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
                    focusManager: focusManager
                    onMetricsChanged: focusManager.updateSection("grid", gridSectionConfig())
                }

                Settings {
                    id: settingsPage
                }
            }
        }
    }

    Component.onCompleted: {
        setupFocusSections()
        focusManager.setFocus("sidebar", sidebarState.lastIndex)
        forceActiveFocus()
    }

    onCurrentPageChanged: {
        if (currentPage !== "home") {
            focusManager.setFocus("sidebar", sidebarState.lastIndex)
        }
    }

    function setupFocusSections() {
        focusManager.registerSection("sidebar", sidebarSectionConfig())
        focusManager.registerSection("grid", gridSectionConfig())
    }

    function sidebarSectionConfig() {
        return {
            count: sidebarModel.count,
            columns: 1,
            onFocus: function(idx) {
                window.sidebarState.lastIndex = idx
            },
            onAccept: function(idx) {
                const entry = sidebarModel.get(idx)
                if (!entry)
                    return
                window.currentPage = entry.page
                if (entry.page === "home" && homePage.itemCount > 0) {
                    focusManager.setFocus("grid", Math.max(0, homePage.currentIndex))
                }
            },
            onCancel: function() {
                if (window.currentPage === "home" && homePage.itemCount > 0) {
                    focusManager.setFocus("grid", Math.max(0, homePage.currentIndex))
                }
            },
            exitRight: function() {
                if (window.currentPage === "home" && homePage.itemCount > 0) {
                    return { section: "grid", index: Math.max(0, homePage.currentIndex) }
                }
                return null
            }
        }
    }

    function gridSectionConfig() {
        return {
            count: homePage.itemCount,
            columns: homePage.columns,
            exitLeft: function() {
                return { section: "sidebar", index: window.sidebarState.lastIndex }
            },
            onFocus: function(idx) {
                homePage.setFocusedIndex(idx)
            },
            onAccept: function(idx) {
                homePage.activateIndex(idx)
            },
            onCancel: function() {
                focusManager.setFocus("sidebar", window.sidebarState.lastIndex)
            }
        }
    }
}
