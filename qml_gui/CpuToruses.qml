import QtQuick
import QtQuick3D
import QtQuick3D.Helpers

Item {
    id: root

    property var coreUsages: []
    property color ringColor: "#6A9A10"

    readonly property int coreCount: coreUsages.length
    readonly property real maxRadius: 78
    readonly property real minRadius: coreCount > 1 ? 22 : 55
    readonly property real radiusStep: coreCount > 1
                                       ? (maxRadius - minRadius) / (coreCount - 1)
                                       : 0
    property var ringAngles: []
    property real ringAngleAccum: 0

    FrameAnimation {
        running: root.coreCount > 0
        onTriggered: {
            root.ringAngleAccum += frameTime
            if (root.ringAngleAccum < 1 / 30)
                return
            const dt = root.ringAngleAccum
            root.ringAngleAccum = 0
            const count = root.coreCount
            const usages = root.coreUsages
            const minDegPerSec = 25
            const maxDegPerSec = 320
            let angles = root.ringAngles
            if (angles.length !== count) {
                angles = Array(count).fill(0)
                root.ringAngles = angles
            }
            for (let i = 0; i < count; ++i) {
                const raw = (usages && i < usages.length)
                            ? Number(usages[i])
                            : 0
                const usage = Number.isFinite(raw)
                              ? Math.max(0, Math.min(100, raw))
                              : 0
                const t = Math.pow(usage / 100, 1.2)
                const speed = minDegPerSec
                              + (maxDegPerSec - minDegPerSec) * t
                angles[i] = (angles[i] + speed * dt) % 360
            }
            root.ringAnglesChanged()
        }
    }

    View3D {
        anchors.fill: parent
        camera: orbitCamera

        environment: SceneEnvironment {
            clearColor: "transparent"
            backgroundMode: SceneEnvironment.Transparent
            antialiasingMode: SceneEnvironment.MSAA
            antialiasingQuality: SceneEnvironment.Low
        }

        PerspectiveCamera {
            id: orbitCamera
            position: Qt.vector3d(0, 160, 125)
            eulerRotation.x: -50
        }

        Repeater3D {
            model: root.coreCount

            Node {
                eulerRotation.x: root.coreCount > 0
                                 ? index * 180 / root.coreCount
                                 : 0
                eulerRotation.y: root.coreCount > 0
                                 ? index * 360 / root.coreCount
                                 : 0

                Model {
                    eulerRotation.z: index < root.ringAngles.length
                                     ? root.ringAngles[index]
                                     : 0

                    geometry: TorusGeometry {
                        radius: root.minRadius + index * root.radiusStep
                        tubeRadius: 1.1
                        rings: 72
                        segments: 16
                    }

                    materials: PrincipledMaterial {
                        baseColor: root.ringColor
                        lighting: PrincipledMaterial.NoLighting
                    }
                }
            }
        }
    }
}
