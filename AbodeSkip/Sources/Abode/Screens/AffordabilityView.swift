import SwiftUI
#if os(iOS)
import UIKit
#endif

/// 1i — Affordability: what you can carry.
///
/// The design shows fixed figures; here the two inputs are live and everything
/// below recomputes, which is what the screen is plainly for.
struct AffordabilityView: View {
    @Environment(\.dismiss) var dismiss

    @State var monthlyIncome = 11_000
    @State var monthlyDebts = 650

    /// 30% of gross, but never above what's left under the 40% ceiling once
    /// existing debts are served. At the design's inputs ($11,000 / $650) this
    /// yields $3,300 and an all-in of $3,508 — both exactly as drawn.
    private var comfortableRent: Int {
        min(thirtyPercent, qualifyingCap)
    }

    /// The most a landlord here would clear you for, after debts.
    ///
    /// The design prints $4,300 on this line while labelling its own bar
    /// "Cap 40% · $4,400". $4,300 doesn't derive from the inputs shown, so this
    /// uses the 40% ceiling less debts, which does — and keeps the two
    /// consistent with each other.
    private var qualifyingCap: Int {
        max(0, fortyPercentCap - monthlyDebts)
    }

    private var thirtyPercent: Int {
        Int((Double(monthlyIncome) * 0.30).rounded())
    }

    private var fortyPercentCap: Int {
        Int((Double(monthlyIncome) * 0.40).rounded())
    }

    private let insurance = 28
    private let utilities = 180

    private var allIn: Int { comfortableRent + insurance + utilities }

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundStyle(DS.Colors.text)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.plain)
                .padding(.bottom, 8)

                Kicker("Affordability")
                Text("What you can carry")
                    .font(.serifDisplay(30))
                    .foregroundStyle(DS.Colors.text)
                    .padding(.top, 6)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 22)
            .padding(.top, 8)
            .padding(.bottom, 8)

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    CurrencyField(label: "Gross monthly income", amount: $monthlyIncome)
                        .padding(.bottom, 16)

                    CurrencyField(label: "Monthly debts (loans, cards)", amount: $monthlyDebts)
                        .padding(.bottom, 20)

                    verdict.padding(.bottom, 20)

                    Kicker("The 30% guide").padding(.bottom, 10)

                    guideBar.padding(.bottom, 8)

                    HStack {
                        Text("30% of income · \(thirtyPercent.usd)")
                        Spacer()
                        Text("Cap 40% · \(fortyPercentCap.usd)")
                    }
                    .font(.prose(11))
                    .foregroundStyle(DS.Colors.ink(0.55))
                    .padding(.bottom, 20)

                    breakdown

                    Text("A guide, not advice. Move-in typically wants first month, last month and one month deposit up front.")
                        .font(.prose(11))
                        .lineSpacing(11 * 0.5)
                        .foregroundStyle(DS.Colors.ink(0.5))
                        .padding(.top, 14)
                }
                .padding(.horizontal, 22)
                .padding(.top, 14)
                .padding(.bottom, 30)
            }
        }
        .background(DS.Colors.bg)
        .hideNavigationBar()
        .scrollDismissesKeyboard(.interactively)
    }

    private var verdict: some View {
        VStack(spacing: 0) {
            Kicker("Comfortable rent").padding(.bottom, 6)

            PriceLabel(amount: comfortableRent, size: 44, showsPerMonth: true, perMonthSize: 16)

            // Single interpolated string rather than Text concatenation —
            // SkipSwiftUI doesn't support the `Text + Text` operator.
            Text("Landlords here want 40× rent in income. You clear it up to \(qualifyingCap.usd).")
            .font(.prose(12))
            .foregroundStyle(DS.Colors.ink(0.6))
            .multilineTextAlignment(.center)
            .padding(.top, 6)
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .overlay {
            RoundedRectangle(cornerRadius: 6).stroke(DS.Colors.accent, lineWidth: 1)
        }
    }

    private var guideBar: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            // The bar spans the whole of gross income, so the gold fill reads as
            // the share of income going to rent and the rule marks the 30% line.
            let fill = min(1, Double(comfortableRent) / Double(max(1, monthlyIncome)))
            let marker = 0.30

            ZStack(alignment: .leading) {
                Capsule().fill(DS.Colors.neutral200)

                Capsule()
                    .fill(DS.Colors.accent)
                    .frame(width: width * fill)

                Rectangle()
                    .fill(DS.Colors.neutral800)
                    .frame(width: 2)
                    .offset(x: width * marker - 1)
            }
        }
        .frame(height: 10)
        .clipShape(Capsule())
    }

    private var breakdown: some View {
        VStack(spacing: 0) {
            row("Rent", comfortableRent)
            row("Renter's insurance", insurance)
            row("Utilities (est.)", utilities)
            row("All-in monthly", allIn, emphasised: true)
        }
    }

    private func row(_ label: String, _ amount: Int, emphasised: Bool = false) -> some View {
        VStack(spacing: 0) {
            HStack {
                Text(label)
                    .font(emphasised ? .proseSemibold(14) : .prose(14))
                    .foregroundStyle(DS.Colors.text)
                Spacer()
                Text(amount.usd)
                    .font(emphasised ? .serifHeading(14) : .serifDisplay(14))

                    .foregroundStyle(emphasised ? DS.Colors.accent800 : DS.Colors.text)
            }
            .padding(.vertical, DS.Space.s2)

            Rule()
        }
    }

    private func hideKeyboard() {
        #if os(iOS)
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil
        )
        #endif
    }
}

