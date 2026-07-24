import SwiftUI

/// 1f — Gallery: the plates, in full. The one screen that inverts the ground,
/// so the plates read as prints laid on a dark table.
struct GalleryView: View {
    @Environment(\.dismiss) private var dismiss

    var listing: Listing
    @Binding var index: Int

    /// Standalone use (previews, direct launch) gets its own storage.
    init(listing: Listing, index: Binding<Int>? = nil) {
        self.listing = listing
        if let index {
            _index = index
        } else {
            _index = .constant(0)
            usesLocalIndex = true
        }
    }

    private var usesLocalIndex = false
    @State private var localIndex = 0

    private var current: Int {
        usesLocalIndex ? localIndex : index
    }

    private func setCurrent(_ value: Int) {
        let clamped = min(max(0, value), listing.photoCount - 1)
        if usesLocalIndex { localIndex = clamped } else { index = clamped }
    }

    /// The design supplies five plates; a listing claims more, so they cycle.
    private func gradient(_ position: Int) -> PlateGradient {
        SampleData.galleryGradients[position % SampleData.galleryGradients.count]
    }

    private func caption(_ position: Int) -> String {
        SampleData.galleryCaptions[position % SampleData.galleryCaptions.count]
    }

    var body: some View {
        VStack(spacing: 0) {
            header

            Spacer(minLength: 0)

            plate

            Spacer(minLength: 0)

            Text(caption(current))
                .font(.prose(12))
                .foregroundStyle(.white.opacity(0.55))
                .multilineTextAlignment(.center)
                .padding(.top, 14)
                .padding(.bottom, 10)
                .padding(.horizontal, 24)
                .id(current)
                .transition(.opacity)

            thumbnails

            footer
        }
        .background(DS.Colors.neutral900.ignoresSafeArea())
    }

    private var plate: some View {
        Plate(
            cornerRadius: 4,
            matColor: Color(hex: 0x26_24_1F),
            ruleColor: Color(hex: 0x26_24_1F)
        ) {
            PlateImage(gradient: gradient(current), motif: .grid)
        }
        .frame(height: 340)
        .padding(.horizontal, 16)
        .id(current)
        .transition(.opacity)
        // Swipe between plates. A drag rather than a paged `TabView`: this view
        // is presented full-screen and needs no page chrome.
        .gesture(
            DragGesture(minimumDistance: 24)
                .onEnded { drag in
                    guard abs(drag.translation.width) > abs(drag.translation.height) else { return }
                    withAnimation(.easeInOut(duration: 0.18)) {
                        setCurrent(current + (drag.translation.width < 0 ? 1 : -1))
                    }
                }
        )
    }

    private var header: some View {
        HStack {
            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.white)
                    .frame(width: 34, height: 34)
                    .background(.white.opacity(0.12), in: Circle())
            }
            .buttonStyle(.plain)

            Spacer()

            Text(listing.name)
                .font(.serifHeading(15))
                .tracking(0.6)
                .foregroundStyle(.white)

            Spacer()

            Text("\(current + 1) / \(listing.photoCount)")
                .font(.prose(12))
                .monospacedDigit()
                .foregroundStyle(.white.opacity(0.6))
                .frame(width: 52, alignment: .trailing)
        }
        .padding(.horizontal, 20)
        .padding(.top, 6)
        .padding(.bottom, 12)
    }

    private var thumbnails: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(0..<listing.photoCount, id: \.self) { position in
                        Button {
                            withAnimation(.easeInOut(duration: 0.18)) { setCurrent(position) }
                        } label: {
                            Plate(
                                cornerRadius: 3,
                                matWidth: 4,
                                matColor: position == current
                                    ? DS.Colors.accent : Color(hex: 0x26_24_1F),
                                ruleColor: position == current
                                    ? DS.Colors.accent : Color(hex: 0x26_24_1F)
                            ) {
                                PlateImage(gradient: gradient(position))
                            }
                            .frame(width: 64, height: 52)
                        }
                        .buttonStyle(.plain)
                        .id(position)
                    }
                }
                .padding(.horizontal, 16)
            }
            .padding(.bottom, 16)
            .onChange(of: current) { _, new in
                withAnimation(.easeInOut(duration: 0.2)) { proxy.scrollTo(new, anchor: .center) }
            }
        }
    }

    private var footer: some View {
        HStack {
            Text("Photos \(listing.photoCount)")
            Spacer()
            Text("Floorplan")
            Spacer()
            Text("Video tour").foregroundStyle(DS.Colors.accent300)
        }
        .font(.prose(12))
        .foregroundStyle(.white.opacity(0.75))
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 10)
        .overlay(alignment: .top) {
            Rectangle().fill(.white.opacity(0.12)).frame(height: 1)
        }
    }
}

#Preview {
    GalleryView(listing: SampleData.alderman)
}
