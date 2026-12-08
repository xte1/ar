import SwiftUI
import ARKit
import RealityKit

struct ARCameraContainer: UIViewRepresentable {
    @Binding var resetTrigger: Bool
    
    func makeUIView(context: Context) -> ARView {
        let arView = ARView(frame: .zero)
        arView.automaticallyConfigureSession = false
        
        let config = ARWorldTrackingConfiguration()
        config.planeDetection = [.horizontal, .vertical]
        if ARWorldTrackingConfiguration.supportsFrameSemantics(.personSegmentationWithDepth) {
            config.frameSemantics.insert(.personSegmentationWithDepth)
        }
        
        arView.session.run(config, options: [.resetTracking, .removeExistingAnchors])
        
        // Add subtle spatial anchor grid indicator
        let anchor = AnchorEntity(world: [0, 0, -1.0])
        arView.scene.addAnchor(anchor)
        
        return arView
    }
    
    func updateUIView(_ uiView: ARView, context: Context) {
        if resetTrigger {
            let config = ARWorldTrackingConfiguration()
            config.planeDetection = [.horizontal, .vertical]
            uiView.session.run(config, options: [.resetTracking, .removeExistingAnchors])
            DispatchQueue.main.async {
                resetTrigger = false
            }
        }
    }
}
