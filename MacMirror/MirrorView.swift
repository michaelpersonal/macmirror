import SwiftUI

struct MirrorView: View {
    @ObservedObject var cameraManager: CameraManager
    @AppStorage("ringBrightness") private var ringBrightness: Double = 0.4
    
    private let ringWidth: CGFloat = 25
    private let mirrorSize: CGFloat = 450
    
    var body: some View {
        ZStack {
            // LED Ring (behind the mirror)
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
            
            // Mirror content (camera feed)
            mirrorContent
                .frame(width: mirrorSize - ringWidth * 2, height: mirrorSize - ringWidth * 2)
                .clipShape(Circle())
        }
        .frame(width: mirrorSize, height: mirrorSize)
        .shadow(color: .black.opacity(0.3), radius: 20, x: 0, y: 10)
        .onScrollWheel { delta in
            withAnimation(.easeOut(duration: 0.1)) {
                let newBrightness = ringBrightness - delta * 0.01
                ringBrightness = max(0, min(1, newBrightness))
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

// Scroll wheel modifier
struct ScrollWheelModifier: ViewModifier {
    let action: (CGFloat) -> Void
    
    func body(content: Content) -> some View {
        content.background(
            ScrollWheelView(action: action)
        )
    }
}

struct ScrollWheelView: NSViewRepresentable {
    let action: (CGFloat) -> Void
    
    func makeNSView(context: Context) -> NSView {
        let view = ScrollWheelNSView()
        view.action = action
        return view
    }
    
    func updateNSView(_ nsView: NSView, context: Context) {}
}

class ScrollWheelNSView: NSView {
    var action: ((CGFloat) -> Void)?
    
    override func scrollWheel(with event: NSEvent) {
        action?(event.deltaY)
    }
}

extension View {
    func onScrollWheel(action: @escaping (CGFloat) -> Void) -> some View {
        modifier(ScrollWheelModifier(action: action))
    }
}
