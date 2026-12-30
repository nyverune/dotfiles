import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Quickshell.Services.Mpris
import ".."

PanelWindow {
    id: root

    // Position at top-right below the topbar
    anchors {
        top: true
        right: true
    }

    margins {
        top: 48
        right: 28
    }

    implicitWidth: 290
    implicitHeight: 60
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.layer: WlrLayer.Bottom

    readonly property var _playerMemory: ({ preferredDbusName: "" })
    property int volumeLevel: 50

    // Pick the active MPRIS player consistently for status, metadata, and controls:
    // 1) Any Playing player (preferring last playing player)
    // 2) Last playing player if still paused or holding metadata
    // 3) Any Paused player with metadata
    // 4) Any player with metadata
    // 5) First available player
    readonly property var activePlayer: {
        const players = Mpris.players.values
        if (!players || players.length === 0) return null

        const preferred = root._playerMemory.preferredDbusName

        let playingFallback = null
        for (let i = 0; i < players.length; i++) {
            const p = players[i]
            if (p && p.playbackState === MprisPlaybackState.Playing) {
                if (p.dbusName === preferred) return p
                if (!playingFallback) playingFallback = p
            }
        }
        if (playingFallback) {
            root._playerMemory.preferredDbusName = playingFallback.dbusName
            return playingFallback
        }

        if (preferred.length > 0) {
            for (let i = 0; i < players.length; i++) {
                const p = players[i]
                if (p && p.dbusName === preferred &&
                    (p.playbackState === MprisPlaybackState.Paused || (p.trackTitle && p.trackTitle.length > 0))) {
                    return p
                }
            }
        }

        for (let i = 0; i < players.length; i++) {
            const p = players[i]
            if (p && p.playbackState === MprisPlaybackState.Paused && p.trackTitle && p.trackTitle.length > 0) {
                return p
            }
        }

        for (let i = 0; i < players.length; i++) {
            const p = players[i]
            if (p && p.trackTitle && p.trackTitle.length > 0) {
                return p
            }
        }

        return players[0]
    }

    readonly property bool isPlaying: activePlayer ? activePlayer.isPlaying : false
    readonly property string trackTitle: activePlayer && activePlayer.trackTitle ? activePlayer.trackTitle : ""
    readonly property string trackArtist: activePlayer && activePlayer.trackArtist ? activePlayer.trackArtist : ""

    Process {
        id: volQueryProc
        command: ["sh", "-c", "wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null | awk '{print int($2 * 100)}'"]
        running: true
        stdout: StdioCollector {
            onTextChanged: {
                let v = parseInt(text.trim())
                if (!isNaN(v) && v >= 0) root.volumeLevel = v
            }
        }
    }

    Timer {
        id: volPollTimer
        interval: 2000
        running: root.trackArtist.length === 0
        repeat: true
        onTriggered: {
            if (!volQueryProc.running) {
                volQueryProc.running = true
            }
        }
    }

    Rectangle {
        id: card
        anchors.fill: parent
        radius: 14
        color: Qt.rgba(Theme.background.r, Theme.background.g, Theme.background.b, 0.72)
        border.color: Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.3)
        border.width: 1

        RowLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 10

            Text {
                text: root.isPlaying ? "󰎆" : "󰓇"
                font.family: Theme.fontFamily
                font.pixelSize: 17
                font.bold: true
                color: root.isPlaying ? Theme.accent : Theme.muted
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Text {
                    text: root.trackTitle.length > 0 ? root.trackTitle : "No Media Playing"
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                    font.bold: true
                    color: Theme.foreground
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                }

                Text {
                    text: root.trackArtist.length > 0 ? root.trackArtist : ("Media Player •  " + root.volumeLevel + "%")
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                    color: Theme.muted
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                }
            }

            // Playback Controls
            RowLayout {
                spacing: 4

                // Previous Track Button
                Rectangle {
                    implicitWidth: 24
                    implicitHeight: 24
                    radius: 6
                    color: prevBtnMouse.containsMouse ? Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.35) : Qt.rgba(Theme.surface.r, Theme.surface.g, Theme.surface.b, 0.45)
                    border.color: prevBtnMouse.containsMouse ? Theme.accent : Qt.rgba(Theme.border.r, Theme.border.g, Theme.border.b, 0.3)
                    border.width: 1

                    Text {
                        anchors.centerIn: parent
                        text: "󰒮"
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        color: prevBtnMouse.containsMouse ? Theme.foreground : Theme.muted
                    }

                    MouseArea {
                        id: prevBtnMouse
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        hoverEnabled: true
                        onClicked: {
                            if (root.activePlayer) {
                                root.activePlayer.previous()
                            }
                        }
                    }
                }

                // Play / Pause Button
                Rectangle {
                    implicitWidth: 26
                    implicitHeight: 24
                    radius: 6
                    color: playBtnMouse.containsMouse ? Theme.primary : Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.28)
                    border.color: Theme.primary
                    border.width: 1

                    Text {
                        anchors.centerIn: parent
                        text: root.isPlaying ? "󰏤" : "󰐊"
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        font.bold: true
                        color: "#FFFFFF"
                    }

                    MouseArea {
                        id: playBtnMouse
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        hoverEnabled: true
                        onClicked: {
                            if (root.activePlayer) {
                                root.activePlayer.togglePlaying()
                            }
                        }
                    }
                }

                // Next Track Button
                Rectangle {
                    implicitWidth: 24
                    implicitHeight: 24
                    radius: 6
                    color: nextBtnMouse.containsMouse ? Qt.rgba(Theme.primary.r, Theme.primary.g, Theme.primary.b, 0.35) : Qt.rgba(Theme.surface.r, Theme.surface.g, Theme.surface.b, 0.45)
                    border.color: nextBtnMouse.containsMouse ? Theme.accent : Qt.rgba(Theme.border.r, Theme.border.g, Theme.border.b, 0.3)
                    border.width: 1

                    Text {
                        anchors.centerIn: parent
                        text: "󰒭"
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                        color: nextBtnMouse.containsMouse ? Theme.foreground : Theme.muted
                    }

                    MouseArea {
                        id: nextBtnMouse
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        hoverEnabled: true
                        onClicked: {
                            if (root.activePlayer) {
                                root.activePlayer.next()
                            }
                        }
                    }
                }
            }
        }
    }
}
