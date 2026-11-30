import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import "./modules"

ShellRoot {
    id: root

    // -------------------------------------------------------------
    // Primary screen (for single-instance UI: OSD & PowerMenu):
    // HDMI-A-1 when connected, otherwise the laptop
    // panel (eDP-1) or the first available screen. Reactive to hotplug.
    // -------------------------------------------------------------
    readonly property var primaryScreen: {
        const screens = Quickshell.screens
        let fallback = null
        for (let i = 0; i < screens.length; i++) {
            const s = screens[i]
            if (s.name === "HDMI-A-1") return s
            if (s.name === "eDP-1") fallback = s
        }
        return fallback ?? (screens.length > 0 ? screens[0] : null)
    }

    // -------------------------------------------------------------
    // Per-monitor UI: top bar + desktop widgets on every screen.
    // Instances are created/destroyed automatically on hotplug.
    // -------------------------------------------------------------
    Variants {
        model: Quickshell.screens

        Scope {
            id: screenScope
            required property var modelData

            PanelWindow {
                screen: screenScope.modelData

                anchors {
                    top: true
                    left: true
                    right: true
                }

                margins {
                    top: 4
                    left: 8
                    right: 8
                    bottom: 0
                }

                implicitHeight: 36
                color: "transparent"

                // Avoid windows overlapping the bar
                exclusiveZone: 40

                WlrLayershell.layer: WlrLayer.Top

                RowLayout {
                    anchors.fill: parent
                    spacing: 8

                    // -------------------------------------------------------------
                    // Left: Workspaces with Nyverune brand diamonds (◆ / ◇)
                    // -------------------------------------------------------------
                    Workspaces {
                        id: workspacesModule
                    }

                    // -------------------------------------------------------------
                    // Center: Placeholder for future widgets (currently empty)
                    // -------------------------------------------------------------
                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                    }

                    // -------------------------------------------------------------
                    // Right: Status modules
                    // -------------------------------------------------------------
                    RowLayout {
                        spacing: 8

                        // Updates available (shown only if > 0)
                        UpdatesStatus {
                            id: updatesModule
                        }

                        // Volume level & mute
                        AudioStatus {
                            id: audioModule
                        }

                        // Microphone in use (shown only when in active use)
                        MicStatus {
                            id: micModule
                        }

                        // Network connection status
                        NetworkStatus {
                            id: networkModule
                        }

                        // Battery percentage & low alert
                        BatteryStatus {
                            id: batteryModule
                        }

                        // Clock (UTC-5 & Date by default, strictly UTC on hover)
                        ClockDate {
                            id: clockModule
                        }
                    }
                }
            }


            // -------------------------------------------------------------
            // Desktop Full-Width Audio Visualizer (Background layer behind all widgets)
            // -------------------------------------------------------------
            DesktopVisualizer {
                screen: screenScope.modelData
            }

            // -------------------------------------------------------------
            // Desktop Background Widgets (OS Stats, Usable Calendar, Media & Memory Hub)
            // -------------------------------------------------------------
            DesktopStats {
                screen: screenScope.modelData
            }

            DesktopCalendar {
                screen: screenScope.modelData
            }

            DesktopMedia {
                screen: screenScope.modelData
            }

            DesktopMemory {
                screen: screenScope.modelData
            }
        }
    }

    // -------------------------------------------------------------
    // On-Screen Display (OSD) for Volume, Mic & Brightness
    // -------------------------------------------------------------
    OSD {
        id: osdWindow
        screen: root.primaryScreen
    }

    // -------------------------------------------------------------
    // IPC Handler for Live Dynamic Theme Reload
    // -------------------------------------------------------------
    IpcHandler {
        target: "theme"
        function reload() {
            Theme.reloadColors()
        }
    }

    // -------------------------------------------------------------
    // Power & Session Menu (Shutdown, Reboot, Lock, Logout, Suspend)
    // -------------------------------------------------------------
    PowerMenu {
        id: powerMenuWindow
        screen: root.primaryScreen
    }
}
