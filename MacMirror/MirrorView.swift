import SwiftUI

struct MirrorView: View {
    @ObservedObject var cameraManager: CameraManager
    
    var body: some View {
        ZStack {
            // Background
            Circle()
                .fill(Color.black)
            
            // Camera feed or status message
            if !cameraManager.isAuthorized {
                VStack(spacing: 12) {
                    Image(systemName: "camera.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.gray)
                    Text("Camera access needed")
                        .foregroundColor(.white)
                    Button("Open Settings") {
                        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Camera") {
                            NSWorkspace.shared.open(url)
                        }
                    }
                    .buttonStyle(.borderedProminent)
                }
            } else if cameraManager.isCameraBusy {
                VStack(spacing: 12) {
                    Image(systemName: "camera.badge.ellipsis")
                        .font(.system(size: 40))
                        .foregroundColor(.gray)
                    Text("Camera is busy")
                        .foregroundColor(.white)
                }
            } else if let frame = cameraManager.currentFrame {
                Image(decorative: frame, scale: 1.0)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 450, height: 450)
                    .clipShape(Circle())
            } else {
                ProgressView()
                    .scaleEffect(1.5)
            }
        }
        .frame(width: 450, height: 450)
    }
}
