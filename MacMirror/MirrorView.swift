import SwiftUI

struct MirrorView: View {
    @ObservedObject var cameraManager: CameraManager
    @AppStorage("ringBrightness") private var ringBrightness: Double = 0.4
    @State private var ringEnabled: Bool = true
    @State private var showControls: Bool = true
    
    private let ringWidth: CGFloat = 25
    private let mirrorSize: CGFloat = 450
    
    var body: some View {
        ZStack {
            // LED Ring (behind the mirror)
            if ringEnabled {
                Circle()
                    .stroke(
                        RadialGradient(
                            gradient: Gradient(colors: [
                                Color.white.opacity(ringBrightness * 0.9),
                                Color(red: 1.0, green: 0.95, blue: 0.85).opacity(ringBrightness),
                                Color(red: 1.0, green: 0.9, blue: 0.7).opacity(ringBrightness * 0.5),
                                Color.clear
                            ]),
                            center: .center,
                            startRadius: mirrorSize / 2 - ringWidth,
                            endRadius: mirrorSize / 2 + ringWidth
                        ),
                        lineWidth: ringWidth * 2
                    )
                    .frame(width: mirrorSize, height: mirrorSize)
                    .blur(radius: 8)
                
                // Inner glow
                Circle()
                    .stroke(
                        Color.white.opacity(ringBrightness * 0.3),
                        lineWidth: 2
                    )
                    .frame(width: mirrorSize - ringWidth * 2 - 4, height: mirrorSize - ringWidth * 2 - 4)
                    .blur(radius: 2)
            }
            
            // Mirror content (camera feed)
            mirrorContent
                .frame(width: mirrorSize - ringWidth * 2, height: mirrorSize - ringWidth * 2)
                .clipShape(Circle())
            
            // Control buttons overlay
            if showControls {
                VStack {
                    Spacer()
                    HStack(spacing: 16) {
                        // Brightness down
                        ControlButton(systemName: "chevron.down") {
                            withAnimation(.easeOut(duration: 0.1)) {
                                ringBrightness = max(0.1, ringBrightness - 0.1)
                            }
                        }
                        .disabled(!ringEnabled)
                        .opacity(ringEnabled ? 1 : 0.4)
                        
                        // Light on/off toggle
                        ControlButton(systemName: ringEnabled ? "lightbulb.fill" : "lightbulb.slash") {
                            withAnimation(.easeOut(duration: 0.2)) {
                                ringEnabled.toggle()
                            }
                        }
                        
                        // Brightness up
                        ControlButton(systemName: "chevron.up") {
                            withAnimation(.easeOut(duration: 0.1)) {
                                ringBrightness = min(1.0, ringBrightness + 0.1)
                            }
                        }
                        .disabled(!ringEnabled)
                        .opacity(ringEnabled ? 1 : 0.4)
                    }
                    .padding(.bottom, 30)
                }
            }
        }
        .frame(width: mirrorSize, height: mirrorSize)
        .shadow(color: .black.opacity(0.3), radius: 20, x: 0, y: 10)
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.2)) {
                showControls = hovering
            }
        }
    }
    
    @ViewBuilder
    private var mirrorContent: some View {
        ZStack {
            Circle()
                .fill(Color.black)
            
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
            } else {
                ProgressView()
                    .scaleEffect(1.5)
            }
        }
    }
}

struct ControlButton: View {
    let systemName: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            ZStack {
                Circle()
                    .fill(.ultraThinMaterial)
                    .frame(width: 44, height: 44)
                
                Circle()
                    .stroke(Color.white.opacity(0.3), lineWidth: 1)
                    .frame(width: 44, height: 44)
                
                Image(systemName: systemName)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.white)
            }
        }
        .buttonStyle(.plain)
        .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 2)
    }
}
