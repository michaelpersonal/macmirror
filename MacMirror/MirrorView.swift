import SwiftUI

struct MirrorView: View {
    var body: some View {
        ZStack {
            // Placeholder - will be camera feed
            Circle()
                .fill(Color.black)
            
            Text("Mirror")
                .foregroundColor(.white)
        }
        .frame(width: 450, height: 450)
    }
}
