import SwiftUI

struct CryptoDetailView: View {
    let priceItem: CryptoPriceItem
    private let formatter: CryptoFormatter = CryptoFormatter.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(priceItem.name)
                .font(.largeTitle)
                .fontWeight(.bold)
                .padding(.horizontal)
            
            Divider()
            
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("USD: $\(formatter.format(value: priceItem.usd))")
                        .font(.body)
                    Spacer()
                }
                .padding(.horizontal)
                
                // show EUR info if contained
                if let eur = priceItem.eur {
                    HStack {
                        Text("EUR: \(formatter.format(value: eur))")
                            .font(.body)
                        Spacer()
                    }
                    .padding(.horizontal)
                }
            }
            .padding(.vertical)
            
            Spacer()
        }
        .navigationTitle(priceItem.name)
        .navigationBarTitleDisplayMode(.inline)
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

