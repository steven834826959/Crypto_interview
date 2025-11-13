import SwiftUI

struct CryptoDetailView: View {
    let priceItem: CryptoPriceItem
    private let formatter: CryptoFormatter = CryptoFormatter.shared
    
    var body: some View {
        ZStack {
            // with background color to adapt for dart mode
            Color(.systemBackground)
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text(priceItem.name)
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .padding(.top, 24)

                    VStack(spacing: 16) {
                        priceRow(title: "USD", value: "$\(formatter.format(value: priceItem.usd))")

                        if let eur = priceItem.eur {
                            priceRow(title: "EUR", value: formatter.format(value: eur))
                        }
                    }
                    .padding()
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 32)
            }
        }
        .navigationTitle(priceItem.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    // enhance row view
    private func priceRow(title: String, value: String) -> some View {
        HStack {
            Text("\(title):")
                .font(.headline)
            Spacer()
            Text(value)
                .font(.body)
                .foregroundColor(.primary)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    NavigationView {
        CryptoDetailView(priceItem: CryptoPriceItem(
            id: 1,
            name: "BTC",
            usd: 88047.57,
            eur: 79242.813,
            tags: [.deposit, .withdrawal]
        ))
    }
}

