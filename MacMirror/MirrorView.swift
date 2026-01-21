import SwiftUI

struct MirrorView: View {
    @ObservedObject var cameraManager: CameraManager
    @AppStorage("ringBrightness") private var ringBrightness: Double = 0.6
    @State private var ringEnabled: Bool = true
    @State private var showControls: Bool = true
    
    private let mirrorWidth: CGFloat = 480
    private let mirrorHeight: CGFloat = 360
    private let cornerRadius: CGFloat = 16
    private let frameWidth: CGFloat = 3
    
    var body: some View {
        ZStack {
            // Outer glow (diffuse light behind frame)
            if ringEnabled {
                RoundedRectangle(cornerRadius: cornerRadius + 8)
                    .fill(
                        Color(red: 1.0, green: 0.95, blue: 0.85)
                            .opacity(ringBrightness * 0.4)
                    )
                    .frame(width: mirrorWidth + 40, height: mirrorHeight + 40)
                    .blur(radius: 25)
                
                // Secondary glow
                RoundedRectangle(cornerRadius: cornerRadius + 4)
                    .fill(
                        Color.white.opacity(ringBrightness * 0.3)
                    )
                    .frame(width: mirrorWidth + 20, height: mirrorHeight + 20)
                    .blur(radius: 12)
            }
            
            // Mirror background
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(Color.black)
                .frame(width: mirrorWidth, height: mirrorHeight)
            
            // Camera feed
            mirrorContent
                .frame(width: mirrorWidth - 4, height: mirrorHeight - 4)
                .clipShape(RoundedRectangle(cornerRadius: cornerRadius - 2))
            
            // LED Frame strip
            if ringEnabled {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(ringBrightness),
                                Color(red: 1.0, green: 0.98, blue: 0.94).opacity(ringBrightness),
                                Color.white.opacity(ringBrightness)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: frameWidth
                    )
                    .frame(width: mirrorWidth - 16, height: mirrorHeight - 16)
                    .blur(radius: 0.5)
                    .shadow(color: .white.opacity(ringBrightness * 0.8), radius: 8, x: 0, y: 0)
                    .shadow(color: Color(red: 1.0, green: 0.95, blue: 0.85).opacity(ringBrightness * 0.5), radius: 15, x: 0, y: 0)
            }
            
            // Control buttons
            if showControls {
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        HStack(spacing: 12) {
                            // Light on/off toggle
                            ControlButton(systemName: ringEnabled ? "lightbulb.fill" : "lightbulb.slash") {
                                withAnimation(.easeOut(duration: 0.2)) {
                                    ringEnabled.toggle()
                                }
                            }
                            
                            // Brightness down
                            ControlButton(systemName: "minus") {
                                withAnimation(.easeOut(duration: 0.1)) {
                                    ringBrightness = max(0.2, ringBrightness - 0.1)
                                }
                            }
                            .disabled(!ringEnabled)
                            .opacity(ringEnabled ? 1 : 0.4)
                            
                            // Brightness up
                            ControlButton(systemName: "plus") {
                                withAnimation(.easeOut(duration: 0.1)) {
                                    ringBrightness = min(1.0, ringBrightness + 0.1)
                                }
                            }
                            .disabled(!ringEnabled)
                            .opacity(ringEnabled ? 1 : 0.4)
                        }
                        .padding(.trailing, 20)
                        .padding(.bottom, 16)
                    }
                }
            }
        }
        .frame(width: mirrorWidth + 50, height: mirrorHeight + 50)
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.2)) {
                showControls = hovering
            }
        }
    }
    
    @ViewBuilder
    private var mirrorContent: some View {
        ZStack {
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
                RoundedRectangle(cornerRadius: 6)
                    .fill(.black.opacity(0.5))
                    .frame(width: 32, height: 32)
                
                RoundedRectangle(cornerRadius: 6)
                    .stroke(Color.white.opacity(0.3), lineWidth: 1)
                    .frame(width: 32, height: 32)
                
                Image(systemName: systemName)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)
            }
        }
        .buttonStyle(.plain)
    }
}
