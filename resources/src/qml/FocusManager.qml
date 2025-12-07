// Centralized focus routing logic for sidebar/grid navigation (related: Main.qml, HomePage.qml).
import QtQuick 2.15

QtObject {
    id: manager

    property var sections: ({})
    property string currentSection: ""
    property int currentIndex: -1

    signal focusChanged(string section, int index)
    signal accepted(string section, int index)
    signal canceled(string section, int index)
    signal moved(string direction, string section, int index)

    function registerSection(name, config) {
        sections[name] = normalized(config)
        if (!currentSection.length) {
            currentSection = name
        }
        clampCurrent()
    }

    function updateSection(name, config) {
        if (!sections[name]) {
            registerSection(name, config)
            return
        }
        sections[name] = mergeConfig(sections[name], config)
        if (name === currentSection) {
            clampCurrent()
        }
    }

    function setFocus(section, index) {
        if (!sections[section]) {
            return
        }
        const previousSection = currentSection
        currentSection = section
        const sec = sections[section]
        if (sec.count <= 0) {
            currentIndex = -1
            focusChanged(section, currentIndex)
            return
        }
        const bounded = Math.max(0, Math.min(index, sec.count - 1))
        if (currentIndex !== bounded || previousSection !== currentSection) {
            currentIndex = bounded
            if (sec.onFocus) {
                sec.onFocus(bounded)
            }
            focusChanged(section, currentIndex)
        } else {
            focusChanged(section, currentIndex)
        }
    }

    function setCurrentIndex(index) {
        if (!currentSection.length) {
            const keys = Object.keys(sections)
            if (!keys.length) {
                return
            }
            currentSection = keys[0]
        }
        setFocus(currentSection, index)
    }

    function getCurrentIndex() {
        return currentIndex
    }

    function getCurrentSection() {
        return currentSection
    }

    function moveLeft() { move(-1, 0) }
    function moveRight() { move(1, 0) }
    function moveUp() { move(0, -1) }
    function moveDown() { move(0, 1) }

    function accept() {
        const sec = sections[currentSection]
        if (!sec) {
            return
        }
        if (sec.onAccept) {
            sec.onAccept(currentIndex)
        }
        accepted(currentSection, currentIndex)
    }

    function cancel() {
        const sec = sections[currentSection]
        if (!sec) {
            return
        }
        if (sec.onCancel) {
            sec.onCancel(currentIndex)
        }
        canceled(currentSection, currentIndex)
    }

    function move(dx, dy) {
        const sec = sections[currentSection]
        if (!sec || sec.count <= 0) {
            attemptExit(sec, dx, dy)
            return
        }
        const columns = Math.max(1, sec.columns)
        let target = currentIndex
        if (dx !== 0) {
            target += dx
        }
        if (dy !== 0) {
            target += (dy * columns)
        }

        const direction = directionLabel(dx, dy)
        if (target < 0 || target >= sec.count) {
            if (!attemptExit(sec, dx, dy)) {
                target = Math.max(0, Math.min(sec.count - 1, target))
                setFocus(currentSection, target)
            }
        } else if (target !== currentIndex) {
            setFocus(currentSection, target)
        }
        moved(direction, currentSection, currentIndex)
    }

    function clampCurrent() {
        if (!currentSection.length) {
            return
        }
        const sec = sections[currentSection]
        if (!sec) {
            return
        }
        if (sec.count <= 0) {
            currentIndex = -1
            focusChanged(currentSection, currentIndex)
            return
        }
        const bounded = Math.max(0, Math.min(currentIndex, sec.count - 1))
        if (bounded !== currentIndex) {
            setFocus(currentSection, bounded)
        }
    }

    function normalized(config) {
        const defaults = {
            count: 0,
            columns: 1,
            wrap: false,
            onFocus: null,
            onAccept: null,
            onCancel: null,
            exitUp: null,
            exitDown: null,
            exitLeft: null,
            exitRight: null
        }
        return mergeConfig(defaults, config)
    }

    function mergeConfig(target, updates) {
        const merged = Object.assign({}, target)
        for (const key in updates) {
            merged[key] = updates[key]
        }
        merged.count = Math.max(0, merged.count || 0)
        merged.columns = Math.max(1, merged.columns || 1)
        return merged
    }

    function attemptExit(section, dx, dy) {
        if (!section) {
            return false
        }
        let exit = null
        if (dx < 0) exit = section.exitLeft
        else if (dx > 0) exit = section.exitRight
        else if (dy < 0) exit = section.exitUp
        else if (dy > 0) exit = section.exitDown

        const target = resolveExit(exit)
        if (target && target.section) {
            setFocus(target.section, target.index || 0)
            return true
        }
        return false
    }

    function resolveExit(exit) {
        if (!exit) {
            return null
        }
        if (exit instanceof Function) {
            return exit()
        }
        return exit
    }

    function directionLabel(dx, dy) {
        if (dx < 0) return "left"
        if (dx > 0) return "right"
        if (dy < 0) return "up"
        if (dy > 0) return "down"
        return "idle"
    }
}
