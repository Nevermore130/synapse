import SwiftUI

/// Synapse's own icon where an app has no usable artwork.
struct DefaultAppIcon: View {
    var size: CGFloat
    var body: some View {
        SynapseBadge()
            .frame(width: size, height: size)
            .clipShape(.rect(cornerRadius: size * 0.225, style: .continuous))
            .accessibilityHidden(true)
    }
}
