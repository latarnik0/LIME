import QtQuick
import QtQuick3D

Item {
    id: root

    property var heights: []
    property int gridSide: 16
    property real maxHeight: 8000

    readonly property real spacing: 1.0
    readonly property real footprint: 0.7
    readonly property real stubHeight: 0.08
    readonly property real sceneMaxHeight: 6
    readonly property real planeThickness: 0.06
    property var displayHeights: []

    Rectangle {
        id: pillarGradientSource
        width: 8
        height: 256
        x: -10000
        y: -10000
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#98D000" }
            GradientStop { position: 1.0; color: "#D4B010" }
        }
    }

    FrameAnimation {
        running: root.gridSide > 0
        onTriggered: {
            const src = root.heights
            const n = root.gridSide * root.gridSide
            let next = root.displayHeights.length === n
                       ? root.displayHeights.slice()
                       : Array(n).fill(0)
            const k = Math.min(1, frameTime * 2)
            for (let i = 0; i < n; ++i) {
                const raw = (src && i < src.length) ? Number(src[i]) : 0
                const target = Number.isFinite(raw) ? Math.max(0, raw) : 0
                next[i] = next[i] + (target - next[i]) * k
            }
            root.displayHeights = next
        }
    }

    View3D {
        anchors.fill: parent
        camera: pillarCamera

        environment: SceneEnvironment {
            clearColor: "transparent"
            backgroundMode: SceneEnvironment.Transparent
            antialiasingMode: SceneEnvironment.MSAA
            antialiasingQuality: SceneEnvironment.High
        }

        Node {
            position: Qt.vector3d(0, 1.5, 0)
            eulerRotation.y: 28

            PerspectiveCamera {
                id: pillarCamera
                position: Qt.vector3d(0, 16, 18)
                eulerRotation.x: -40
                clipNear: 0.1
                clipFar: 200
            }
        }

        DirectionalLight {
            eulerRotation.x: -55
            eulerRotation.y: 30
            brightness: 1.45
            color: "#F5FFE0"
            ambientColor: "#2A3520"
        }

        DirectionalLight {
            eulerRotation.x: -25
            eulerRotation.y: -55
            brightness: 0.5
            color: "#E8F8B0"
        }

        DirectionalLight {
            eulerRotation.x: -35
            eulerRotation.y: 140
            brightness: 0.35
            color: "#D4E890"
        }

        PrincipledMaterial {
            id: pillarMaterial
            baseColor: "#FFFFFF"
            baseColorMap: Texture {
                sourceItem: pillarGradientSource
            }
            emissiveMap: Texture {
                sourceItem: pillarGradientSource
            }
            emissiveFactor: Qt.vector3d(0.65, 0.9, 0.18)
            roughness: 0.32
            metalness: 0.28
            clearcoatAmount: 0.35
            clearcoatRoughnessAmount: 0.28
            specularAmount: 0.55
            lighting: PrincipledMaterial.FragmentLighting
        }

        Model {
            source: "#Cube"
            y: -root.planeThickness / 2
            scale: Qt.vector3d(root.gridSide * root.spacing / 100,
                               root.planeThickness / 100,
                               root.gridSide * root.spacing / 100)
            materials: PrincipledMaterial {
                baseColor: Qt.rgba(0.20, 0.30, 0.10, 0.55)
                roughness: 0.92
                metalness: 0
                opacity: 0.55
                alphaMode: PrincipledMaterial.Blend
                specularAmount: 0.2
                lighting: PrincipledMaterial.FragmentLighting
            }
        }

        Repeater3D {
            model: root.gridSide * root.gridSide

            Model {
                source: "#Cube"

                readonly property int col: index % root.gridSide
                readonly property int row: Math.floor(index / root.gridSide)
                readonly property real dataH: index < root.displayHeights.length
                                               ? root.displayHeights[index]
                                               : 0
                readonly property real sceneH: root.stubHeight
                                                + (root.maxHeight > 0
                                                   ? Math.max(0, dataH) / root.maxHeight
                                                   : 0) * root.sceneMaxHeight

                x: (col - (root.gridSide - 1) / 2) * root.spacing
                y: sceneH / 2
                z: (row - (root.gridSide - 1) / 2) * root.spacing
                scale: Qt.vector3d(root.footprint / 100, sceneH / 100, root.footprint / 100)

                materials: [pillarMaterial]
            }
        }
    }
}
