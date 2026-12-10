import QtQuick
import QtQuick3D
import QtQuick3D.Helpers

Item {
    id: root

    property real usage: 0
    property bool available: false

    property real displayUsage: 0
    property real softGlowLastT: -1
    property real softGlowPaintAccum: 0

    readonly property real t: available
                              ? Math.max(0, Math.min(1, displayUsage / 100))
                              : 0
    readonly property real coreScale: 0.85 + t * 0.35
    readonly property real emissiveStrength: available ? (0.18 + t * 1.25) : 0.04
    readonly property real lightBrightness: available ? (0.3 + t * 3.2) : 0.1
    readonly property color glowColor: Qt.rgba(
        0.72 - t * 0.08,
        0.88 + t * 0.08,
        0.08 - t * 0.06,
        1)
    readonly property real softGlowOpacity: available ? (0.28 + t * 0.42) : 0.1

    FrameAnimation {
        running: true
        onTriggered: {
            const raw = Number(root.usage)
            const target = root.available && Number.isFinite(raw)
                           ? Math.max(0, Math.min(100, raw))
                           : 0
            const k = Math.min(1, frameTime * 2)
            root.displayUsage = root.displayUsage + (target - root.displayUsage) * k

            root.softGlowPaintAccum += frameTime
            if (root.softGlowPaintAccum < 1 / 12)
                return
            root.softGlowPaintAccum = 0
            if (Math.abs(root.t - root.softGlowLastT) < 0.01)
                return
            root.softGlowLastT = root.t
            softGlow.requestPaint()
        }
    }

    function rgbaStop(c, a) {
        return "rgba("
               + Math.round(c.r * 255) + ", "
               + Math.round(c.g * 255) + ", "
               + Math.round(c.b * 255) + ", "
               + a + ")"
    }

    Canvas {
        id: softGlow
        anchors.centerIn: parent
        width: Math.min(parent.width, parent.height) * 1.25
        height: width
        opacity: root.softGlowOpacity
        antialiasing: true
        renderStrategy: Canvas.Cooperative

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        onPaint: {
            const ctx = getContext("2d")
            const w = width
            const h = height
            ctx.reset()
            ctx.clearRect(0, 0, w, h)
            const cx = w * 0.5
            const cy = h * 0.5
            const r = Math.min(cx, cy)
            const g = ctx.createRadialGradient(cx, cy, r * 0.12, cx, cy, r)
            const c = root.glowColor
            g.addColorStop(0.0, root.rgbaStop(c, 0.65))
            g.addColorStop(0.35, root.rgbaStop(c, 0.22))
            g.addColorStop(0.7, root.rgbaStop(c, 0.06))
            g.addColorStop(1.0, root.rgbaStop(c, 0.0))
            ctx.fillStyle = g
            ctx.beginPath()
            ctx.arc(cx, cy, r, 0, Math.PI * 2)
            ctx.fill()
        }
    }

    View3D {
        anchors.fill: parent
        camera: sphereCamera
        renderMode: View3D.Offscreen

        environment: ExtendedSceneEnvironment {
            clearColor: "transparent"
            backgroundMode: SceneEnvironment.Transparent
            antialiasingMode: SceneEnvironment.MSAA
            antialiasingQuality: SceneEnvironment.Medium
            fxaaEnabled: false

            glowEnabled: true
            glowQualityHigh: false
            glowUseBicubicUpscale: false
            glowBlendMode: ExtendedSceneEnvironment.GlowBlendMode.Screen
            glowHDRMinimumValue: 0.22
            glowHDRMaximumValue: 6
            glowBloom: 0.04 + root.t * 0.12
            glowIntensity: 0.1 + root.t * 0.22
            glowStrength: 0.75 + root.t * 0.55
            glowLevel: ExtendedSceneEnvironment.GlowLevel.Two
                       | ExtendedSceneEnvironment.GlowLevel.Three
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
            color: "#F5FFE0"
            ambientColor: "#2A3520"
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
                baseColor: root.glowColor
                roughness: 0.35
                metalness: 0.15
                emissiveFactor: Qt.vector3d(
                    root.glowColor.r * root.emissiveStrength,
                    root.glowColor.g * root.emissiveStrength,
                    root.glowColor.b * root.emissiveStrength)
                lighting: PrincipledMaterial.FragmentLighting
            }
        }
    }
}
