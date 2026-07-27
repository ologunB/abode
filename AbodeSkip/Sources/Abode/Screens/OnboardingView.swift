import SwiftUI

/// 1a — Onboarding, the welcome plate.
struct OnboardingView: View {
    @Environment(AppState.self) var state

    var body: some View {
        @Bindable var state = state

        return VStack(spacing: 0) {
            // The plate runs to the edges here: no side mat, only the bottom
            // border, so the image reads as tipped onto the page.
            PlateImage(
                gradient: PlateGradient([0xEF_E3_CB, 0xCD_B6_8D, 0xA4_85_5B], midpoint: 0.52, angle: 158),
                motif: .archTall,
                strokeOpacity: 0.5
            )
            // Wants the design's 430pt, but the copy below is fixed-size and
            // takes precedence, so on a shorter device the plate gives way
            // rather than the headline truncating.
            .frame(maxWidth: .infinity)
            .frame(minHeight: 240, idealHeight: 430, maxHeight: 430)
            .overlay(alignment: .top) {
                Wordmark(size: 15, tracking: 6.3, color: Color(hex: 0x3A_27_0D))
                    .padding(.top, 60)
            }
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(DS.Colors.surface)
                    .frame(height: 6)
            }
            // `.ignoresSafeArea` isn't honored at the SkipFuse root on Android,
            // so the status-bar strip above the plate is filled with the plate's
            // top gradient colour instead — it reads as a continuous plate.
            .background(Color(hex: 0xEF_E3_CB), ignoresSafeAreaEdges: .top)

            VStack(alignment: .leading, spacing: 0) {
                Kicker("Apartments, considered")
                    .padding(.bottom, 12)

                Text("The right rooms,\nfound quietly.")
                    .font(.serifDisplay(40))
                    .lineSpacing(40 * 0.04)
                    .foregroundStyle(DS.Colors.text)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, 14)

                Text("A curated register of rentals in Brooklyn — no clamour, no boosted posts. Save what you love, tour on your terms.")
                    .font(.prose(14))
                    .lineSpacing(14 * 0.55)
                    .foregroundStyle(DS.Colors.ink(0.68))
                    .fixedSize(horizontal: false, vertical: true)

                SegmentedControl(
                    options: IntentKind.allCases.map { ($0, $0.label) },
                    selection: $state.intent
                )
                .padding(.top, 22)
                .padding(.bottom, 16)

                NavigationLink(value: AuthRoute.signUp) {
                    Text("Create an account")
                        .font(.serifHeading(14))
                        .foregroundStyle(DS.Colors.accent)
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, DS.Space.s3 * 1.2)
                        .padding(.vertical, DS.Space.s2)
                        .overlay {
                            RoundedRectangle(cornerRadius: DS.Radius.md)
                                .stroke(DS.Colors.accent, lineWidth: 1)
                        }
                }
                .buttonStyle(.plain)
                .padding(.bottom, DS.Space.s2)

                NavigationLink(value: AuthRoute.signIn) {
                    Text("I already have one")
                        .font(.serifHeading(14))
                        .foregroundStyle(DS.Colors.accent)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, DS.Space.s2)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 30)
            .padding(.top, 30)
            .padding(.bottom, 40)
            .fixedSize(horizontal: false, vertical: true)

        }
        .background(DS.Colors.bg)
        .hideNavigationBar()
        .navigationDestination(for: AuthRoute.self) { AuthView(mode: $0) }
    }
}

