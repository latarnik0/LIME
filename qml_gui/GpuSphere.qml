import QtQuick
import QtQuick3D
import QtQuick3D.Helpers

Item {
    id: root

    property real usage: 0
    property bool available: false

    property real displayUsage: 0

    readonly property real t: available
                              ? Math.max(0, Math.min(1, displayUsage / 100))
                              : 0
    readonly property real coreScale: 0.85 + t * 0.35
    readonly property real haloScale: 1.35 + t * 0.55
    readonly property real emissiveStrength: available ? (0.2 + t * 1.55) : 0.05
    readonly property real lightBrightness: available ? (0.35 + t * 4.5) : 0.12
    readonly property color glowColor: Qt.rgba(
        0.37 + t * 0.55,
        0.78 + t * 0.2,
        0.85 + t * 0.15,
        1)

    FrameAnimation {
        running: true
        onTriggered: {
            const raw = Number(root.usage)
            const target = root.available && Number.isFinite(raw)
                           ? Math.max(0, Math.min(100, raw))
                           : 0
            const k = Math.min(1, frameTime * 2)
            root.displayUsage = root.displayUsage + (target - root.displayUsage) * k
        }
    }

    View3D {
        anchors.fill: parent
        camera: sphereCamera

        environment: ExtendedSceneEnvironment {
            clearColor: "transparent"
            backgroundMode: SceneEnvironment.Transparent
            antialiasingMode: SceneEnvironment.MSAA
            antialiasingQuality: SceneEnvironment.High

            glowEnabled: true
            glowQualityHigh: true
            glowBlendMode: ExtendedSceneEnvironment.GlowBlendMode.Screen
            glowHDRMinimumValue: 0.12
            glowHDRMaximumValue: 8
            glowBloom: 0.12 + root.t * 0.4
            glowIntensity: 0.3 + root.t * 0.85
            glowStrength: 0.55 + root.t * 0.85
            glowLevel: ExtendedSceneEnvironment.GlowLevel.One
                       | ExtendedSceneEnvironment.GlowLevel.Two
                       | ExtendedSceneEnvironment.GlowLevel.Three
                       | ExtendedSceneEnvironment.GlowLevel.Four
        }

        PerspectiveCamera {
            id: sphereCamera
            position: Qt.vector3d(0, 0, 320)
            clipNear: 1
            clipFar: 1000
        }

        DirectionalLight {
            eulerRotation.x: -35
            eulerRotation.y: 25
            brightness: 0.55
            ambientColor: "#223344"
        }

        PointLight {
            position: Qt.vector3d(0, 20, 80)
            color: root.glowColor
            brightness: root.lightBrightness
            constantFade: 1
            linearFade: 0
            quadraticFade: 0
        }

        Model {
            source: "#Sphere"
            scale: Qt.vector3d(root.coreScale, root.coreScale, root.coreScale)
            materials: PrincipledMaterial {
                baseColor: "#5EC8D8"
                roughness: 0.35
                metalness: 0.15
                emissiveFactor: Qt.vector3d(
                    root.glowColor.r * root.emissiveStrength,
                    root.glowColor.g * root.emissiveStrength,
                    root.glowColor.b * root.emissiveStrength)
                lighting: PrincipledMaterial.FragmentLighting
            }
        }

        Model {
            source: "#Sphere"
            scale: Qt.vector3d(root.haloScale, root.haloScale, root.haloScale)
            materials: PrincipledMaterial {
                baseColor: Qt.rgba(root.glowColor.r, root.glowColor.g, root.glowColor.b,
                                   0.06 + root.t * 0.18)
                roughness: 1
                metalness: 0
                opacity: 0.06 + root.t * 0.22
                alphaMode: PrincipledMaterial.Blend
                emissiveFactor: Qt.vector3d(
                    root.glowColor.r * root.emissiveStrength * 0.35,
                    root.glowColor.g * root.emissiveStrength * 0.35,
                    root.glowColor.b * root.emissiveStrength * 0.35)
                lighting: PrincipledMaterial.NoLighting
            }
        }
    }
}
