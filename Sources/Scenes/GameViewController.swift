import UIKit
import SceneKit

class GameViewController: UIViewController {
    private var scnView: SCNView!
    private var scene: SCNScene!

    override func viewDidLoad() {
        super.viewDidLoad()
        setupScene()
        setupCamera()
        setupLighting()
        setupBackground()
        loadCharacter()
        setupOverlay()
    }

    override var prefersStatusBarHidden: Bool { true }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .landscape }

    private func setupScene() {
        scene = SCNScene()
        scnView = SCNView(frame: view.bounds)
        scnView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        scnView.scene = scene
        scnView.antialiasingMode = .multisampling4X
        scnView.backgroundColor = .black
        view.addSubview(scnView)
    }

    private func setupCamera() {
        let cameraNode = SCNNode()
        cameraNode.camera = SCNCamera()
        cameraNode.camera?.fieldOfView = 60
        cameraNode.camera?.zNear = 0.1
        cameraNode.camera?.zFar = 4096
        // 模型高度约85单位，相机需要拉远才能看到全貌
        cameraNode.position = SCNVector3(0, 40, 120)
        cameraNode.look(at: SCNVector3(0, 40, 0))
        scene.rootNode.addChildNode(cameraNode)
    }

    private func setupLighting() {
        let lightNode = SCNNode()
        lightNode.light = SCNLight()
        lightNode.light?.type = .directional
        lightNode.light?.intensity = 1500
        lightNode.light?.color = UIColor.white
        lightNode.eulerAngles = SCNVector3(Float(-56.742 * .pi / 180), 0, 0)
        lightNode.position = SCNVector3(0, 33.098, 21.707)
        scene.rootNode.addChildNode(lightNode)

        let ambientNode = SCNNode()
        ambientNode.light = SCNLight()
        ambientNode.light?.type = .ambient
        ambientNode.light?.intensity = 300
        scene.rootNode.addChildNode(ambientNode)
    }

    private func setupBackground() {
        // Load from bundle directly
        if let path = Bundle.main.path(forResource: "ui_main_tex_b_01", ofType: "jpg") {
            scene.background.contents = UIImage(contentsOfFile: path)
        } else {
            scene.background.contents = UIImage(named: "ui_main_tex_b_01")
        }
    }

    private func loadCharacter() {
        let node: SCNNode

        if let url = Bundle.main.url(forResource: "People", withExtension: "scn"),
           let modelScene = try? SCNScene(url: url) {
            node = modelScene.rootNode.clone()
        } else {
            // Fallback: placeholder capsule
            let capsule = SCNCapsule(capRadius: 0.3, height: 2.0)
            capsule.firstMaterial?.diffuse.contents = UIColor.gray
            node = SCNNode(geometry: capsule)
        }

        node.position = SCNVector3(0, 0, 0)
        node.eulerAngles.y = Float(120.0 * .pi / 180.0)

        // Apply texture
        if let texPath = Bundle.main.path(forResource: "People", ofType: "png") {
            let texture = UIImage(contentsOfFile: texPath)
            node.enumerateChildNodes { child, _ in
                child.geometry?.materials.forEach { $0.diffuse.contents = texture }
            }
        }

        scene.rootNode.addChildNode(node)

        // 120°/s = 360° in 3s
        let rotate = SCNAction.rotateBy(x: 0, y: .pi * 2, z: 0, duration: 3)
        node.runAction(.repeatForever(rotate))
    }

    private func setupOverlay() {
        let overlay = OverlayView(frame: view.bounds)
        overlay.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(overlay)
    }
}
