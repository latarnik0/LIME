import QtQuick
import QtQuick3D
import QtQuick3D.Helpers

Item {
    id: root

    property var coreUsages: []

    readonly property int coreCount: coreUsages.length
    readonly property real maxRadius: 78
    readonly property real minRadius: coreCount > 1 ? 22 : 55
    readonly property real radiusStep: coreCount > 1
                                       ? (maxRadius - minRadius) / (coreCount - 1)
                                       : 0
    property var ringAngles: []

    FrameAnimation {
        running: root.coreCount > 0
        onTriggered: {
            const count = root.coreCount
            const usages = root.coreUsages
            const dt = frameTime
            const minDegPerSec = 25
            const maxDegPerSec = 320
            let angles = root.ringAngles.length === count
                         ? root.ringAngles.slice()
                         : Array(count).fill(0)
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
            root.ringAngles = angles
        }
    }

    View3D {
        anchors.fill: parent
        camera: orbitCamera

        environment: ExtendedSceneEnvironment {
            clearColor: "transparent"
            backgroundMode: SceneEnvironment.Transparent
            antialiasingMode: SceneEnvironment.MSAA
            antialiasingQuality: SceneEnvironment.High

            glowEnabled: true
            glowQualityHigh: false
            glowBlendMode: ExtendedSceneEnvironment.GlowBlendMode.Screen
            glowHDRMinimumValue: 0.8
            glowHDRMaximumValue: 4
            glowBloom: 0.18
            glowIntensity: 0.45
            glowStrength: 0.9
            glowLevel: ExtendedSceneEnvironment.GlowLevel.Two
                       | ExtendedSceneEnvironment.GlowLevel.Three
        }

        PerspectiveCamera {
            id: orbitCamera
            position: Qt.vector3d(0, 160, 125)
            eulerRotation.x: -50
        }

        DirectionalLight {
            eulerRotation.x: -50
            eulerRotation.y: 30
            brightness: 1.1
            color: "#F5FFE0"
            ambientColor: "#D4F090"
        }

        PrincipledMaterial {
            id: torusGlow
            baseColor: "#D8FF60"
            metalness: 0
            roughness: 0.4
            emissiveFactor: Qt.vector3d(1.1, 1.7, 0.12)
            lighting: PrincipledMaterial.FragmentLighting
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

                    materials: torusGlow
                }
            }
        }
    }
}
