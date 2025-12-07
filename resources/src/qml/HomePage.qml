// Launcher landing grid with placeholder titles.
import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15

Item {
    id: root
    property alias currentIndex: grid.currentIndex

    signal requestLaunch()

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
            onTileActivated: App.launchGame("/usr/bin/xdg-open")
        }
    }

    function moveFocus(dx, dy) {
        const columns = Math.max(1, Math.floor(width / grid.cellWidth));
        let nextIndex = grid.currentIndex + dx + (dy * columns);
        nextIndex = Math.max(0, Math.min(gameModel.count - 1, nextIndex));
        grid.currentIndex = nextIndex;
    }

    function activateCurrent() {
        if (grid.currentItem && grid.currentItem.activate) {
            grid.currentItem.activate();
        } else {
            App.launchGame("/usr/bin/xdg-open");
        }
    }
}
