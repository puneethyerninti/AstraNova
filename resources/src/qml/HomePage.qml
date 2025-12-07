// Launcher landing grid wired into the shared focus system (related: Main.qml, FocusManager.qml).
import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Item {
    id: root
    property alias currentIndex: grid.currentIndex
    property var focusManager: null
    readonly property int itemCount: gameModel.count
    property int columns: Math.max(1, Math.floor(width / grid.cellWidth))

    signal requestLaunch()
    signal metricsChanged(int count, int columns)

    ListModel {
        id: gameModel
        ListElement { title: "Nebula Drift"; subtitle: "Racing Prototype" }
        ListElement { title: "Quantum Forge"; subtitle: "Build worlds" }
        ListElement { title: "Startrail"; subtitle: "Arcade" }
        ListElement { title: "Echo Rift"; subtitle: "Immersive story" }
        ListElement { title: "Pulse Runner"; subtitle: "Speedrun" }
        ListElement { title: "Aurora TD"; subtitle: "Defense" }
        ListElement { title: "Binary Bloom"; subtitle: "Puzzle" }
        ListElement { title: "Solaris Ops"; subtitle: "Tactics" }
        ListElement { title: "Mythos"; subtitle: "Adventure" }
        ListElement { title: "Glacial Rift"; subtitle: "Survival" }
        ListElement { title: "Flux Harbor"; subtitle: "Casual" }
        ListElement { title: "Zenith"; subtitle: "Sandbox" }
    }

    GridView {
        id: grid
        anchors.fill: parent
        cellWidth: 240
        cellHeight: 190
        model: gameModel
        focus: true
        boundsBehavior: Flickable.StopAtBounds
        interactive: true
        clip: true
        delegate: GameTile {
            width: grid.cellWidth - 20
            height: grid.cellHeight - 20
            title: model.title
            subtitle: model.subtitle
            selected: GridView.isCurrentItem
            focused: root.focusManager && root.focusManager.getCurrentSection() === "grid" && root.focusManager.getCurrentIndex() === index
            onActivated: root.activateIndex(index)
        }

        onCurrentIndexChanged: {
            if (!root.focusManager)
                return
            if (root.focusManager.getCurrentSection() === "grid" && root.focusManager.getCurrentIndex() !== grid.currentIndex) {
                root.focusManager.setFocus("grid", grid.currentIndex)
            }
        }
    }

    function setFocusedIndex(idx) {
        grid.currentIndex = Math.max(0, Math.min(gameModel.count - 1, idx))
    }

    function activateIndex(idx) {
        const bounded = Math.max(0, Math.min(gameModel.count - 1, idx))
        grid.currentIndex = bounded
        if (grid.currentItem && grid.currentItem.activate) {
            grid.currentItem.activate()
        } else {
            App.launchGame("/usr/bin/xdg-open")
        }
    }

    function moveFocus(dx, dy) {
        const cols = columns
        let nextIndex = grid.currentIndex + dx + (dy * cols)
        nextIndex = Math.max(0, Math.min(gameModel.count - 1, nextIndex))
        grid.currentIndex = nextIndex
    }

    function activateCurrent() {
        activateIndex(grid.currentIndex)
    }

    Component.onCompleted: metricsChanged(gameModel.count, columns)
    onColumnsChanged: metricsChanged(gameModel.count, columns)
}
