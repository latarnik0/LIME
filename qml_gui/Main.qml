import QtQuick
import QtQuick.Layouts

Window {
    id: root

    readonly property var lime: typeof Lime !== "undefined" ? Lime : null
    readonly property color limeBg: Qt.rgba(0.06, 0.10, 0.03, 0.82)
    readonly property color limePanel: Qt.rgba(0.05, 0.09, 0.025, 0.62)
    readonly property color limeText: "#D8F090"
    readonly property color limeMuted: "#8AAA50"
    readonly property color limeBorder: "#66486020"
    readonly property color limeAccent: "#A8E800"
    readonly property color limeAccentDim: "#3E6A10"
    readonly property color limeRing: "#6A9A10"
    readonly property string limeFontFamily: "Ubuntu Mono"

    width: 1000
    height: 1000
    minimumWidth: 480
    minimumHeight: 320
    visible: true
    title: "lime"
    color: root.limeBg

    function formatGiB(kb) {
        const n = Number(kb)
        if (!Number.isFinite(n))
            return "—"
        return (n / 1048576).toFixed(1)
    }
    flags: Qt.Window | Qt.FramelessWindowHint

    MouseArea {
        anchors.fill: parent
        z: 0
        property real px: 0
        property real py: 0
        onPressed: (m) => { px = m.x; py = m.y }
        onPositionChanged: (m) => {
            if (!pressed) return
            root.x += m.x - px
            root.y += m.y - py
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 10
        z: 1

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 36
            Layout.maximumHeight: 36
            color: root.limePanel
            border.color: root.limeBorder
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 16

                Text {
                    text: root.lime ? root.lime.hostname : "—"
                    color: root.limeText
                    font.family: root.limeFontFamily
                    font.pixelSize: 12
                    elide: Text.ElideRight
                    Layout.preferredWidth: 120
                }
                Text {
                    text: "up " + (root.lime ? root.lime.uptime : "—")
                    color: root.limeMuted
                    font.family: root.limeFontFamily
                    font.pixelSize: 12
                }
                Text {
                    text: root.lime ? root.lime.battery : "—"
                    color: root.limeMuted
                    font.family: root.limeFontFamily
                    font.pixelSize: 12
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
                Text {
                    text: root.lime ? root.lime.kernelVersion : "—"
                    color: root.limeMuted
                    font.family: root.limeFontFamily
                    font.pixelSize: 12
                    elide: Text.ElideLeft
                    horizontalAlignment: Text.AlignRight
                    Layout.preferredWidth: 180
                }
            }
        }

        GridLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            columns: 2
            rows: 2
            columnSpacing: 10
            rowSpacing: 10

            Repeater {
                model: 4
                Rectangle {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    color: root.limePanel
                    border.color: root.limeBorder
                    border.width: 1
                    radius: 0

                    ColumnLayout {
                        visible: index === 0
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 8

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Text {
                                text: "CPU " + (root.lime ? root.lime.cpuUsage.toFixed(0) : "—") + "%"
                                color: root.limeText
                                font.family: root.limeFontFamily
                                font.pixelSize: 14
                                Layout.fillWidth: true
                            }
                            Text {
                                text: root.lime
                                      ? (root.lime.cpuTemp + "°C  ·  "
                                         + (root.lime.cpuFreqMhz >= 1000
                                            ? (root.lime.cpuFreqMhz / 1000).toFixed(2) + " GHz"
                                            : root.lime.cpuFreqMhz + " MHz"))
                                      : "—"
                                color: root.limeMuted
                                font.family: root.limeFontFamily
                                font.pixelSize: 12
                                horizontalAlignment: Text.AlignRight
                            }
                        }

                        CpuToruses {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            coreUsages: root.lime ? root.lime.perCoreUsage : []
                            ringColor: root.limeRing
                        }
                    }

                    ColumnLayout {
                        visible: index === 1
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 8

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Text {
                                text: "RAM " + (root.lime ? root.lime.ramUsage.toFixed(0) : "—") + "%"
                                color: root.limeText
                                font.family: root.limeFontFamily
                                font.pixelSize: 14
                                Layout.fillWidth: true
                            }
                            Text {
                                text: root.lime
                                      ? (root.formatGiB(root.lime.ramUsedKb) + " / "
                                         + root.formatGiB(root.lime.ramTotalKb) + " GiB")
                                      : "—"
                                color: root.limeMuted
                                font.family: root.limeFontFamily
                                font.pixelSize: 12
                                horizontalAlignment: Text.AlignRight
                            }
                        }

                        RamPillars {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            heights: root.lime ? root.lime.ramPillarHeights : []
                            gridSide: root.lime ? root.lime.ramGridSide : 16
                            maxHeight: root.lime ? root.lime.ramPillarMax : 8000
                        }
                    }

                    ColumnLayout {
                        visible: index === 2
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 8

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Text {
                                text: root.lime && root.lime.gpuAvailable
                                      ? ("GPU " + root.lime.gpuUsage.toFixed(0) + "%")
                                      : "GPU N/A"
                                color: root.limeText
                                font.family: root.limeFontFamily
                                font.pixelSize: 14
                                Layout.fillWidth: true
                            }
                            Text {
                                text: root.lime && root.lime.gpuAvailable
                                      ? ((root.lime.gpuFreqMhz >= 1000
                                          ? (root.lime.gpuFreqMhz / 1000).toFixed(2) + " GHz"
                                          : root.lime.gpuFreqMhz + " MHz")
                                         + "  ·  "
                                         + root.lime.gpuMemUsedMiB.toFixed(0) + " MiB")
                                      : "—"
                                color: root.limeMuted
                                font.family: root.limeFontFamily
                                font.pixelSize: 12
                                horizontalAlignment: Text.AlignRight
                            }
                        }

                        GpuSphere {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            usage: root.lime ? root.lime.gpuUsage : 0
                            available: root.lime ? root.lime.gpuAvailable : false
                        }
                    }

                    ColumnLayout {
                        visible: index === 3
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 8

                        IoChart {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            title: "Disk I/O"
                            upName: "rd"
                            downName: "wr"
                            upValue: root.lime ? root.lime.diskReadBps : 0
                            downValue: root.lime ? root.lime.diskWriteBps : 0
                            upColor: root.limeAccent
                            downColor: root.limeAccentDim
                            titleColor: root.limeText
                            axisColor: root.limeBorder
                            fontFamily: root.limeFontFamily
                            statsSource: root.lime
                        }

                        IoChart {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            title: "Net I/O"
                            upName: "rx"
                            downName: "tx"
                            upValue: root.lime ? root.lime.netRxBps : 0
                            downValue: root.lime ? root.lime.netTxBps : 0
                            upColor: root.limeAccent
                            downColor: "#A88800"
                            titleColor: root.limeText
                            axisColor: root.limeBorder
                            fontFamily: root.limeFontFamily
                            statsSource: root.lime
                        }
                    }
                }
            }
        }
    }

    MouseArea {
        width: 16
        height: 16
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        z: 2
        cursorShape: Qt.SizeFDiagCursor
        property real sx: 0
        property real sy: 0
        property int sw: 0
        property int sh: 0
        onPressed: (m) => {
            sx = m.x; sy = m.y
            sw = root.width; sh = root.height
        }
        onPositionChanged: (m) => {
            if (!pressed) return
            root.width = Math.max(root.minimumWidth, sw + (m.x - sx))
            root.height = Math.max(root.minimumHeight, sh + (m.y - sy))
        }
    }
}
