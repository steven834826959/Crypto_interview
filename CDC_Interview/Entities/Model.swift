import Foundation

enum Tag: String, Decodable {
    case deposit = "deposit"
    case withdrawal = "withdrawal"
}

struct USDPrice: Decodable {
    struct Price: Decodable, Identifiable {
        let id: Int
        let name: String
        let usd: Decimal
        let tags: [Tag]
    }

    let data: [Price]
}

struct AllPrice: Decodable {
    struct Price: Decodable, Identifiable {
        struct PriceRecord: Decodable {
            let usd: Decimal
            let eur: Decimal
        }
        
        let id: Int
        let name: String
        let price: PriceRecord
        let tags: [Tag]
    }

    let data: [Price]
}

// Unified model for displaying prices include USD & EUR
struct CryptoPriceItem: Identifiable {
    let id: Int
    let name: String
    let usd: Decimal
    let eur: Decimal?
    let tags: [Tag]
    
    init(id: Int, name: String, usd: Decimal, eur: Decimal? = nil, tags: [Tag] = []) {
        self.id = id
        self.name = name
        self.usd = usd
        self.eur = eur
        self.tags = tags
    }
    
    init(from usdPrice: USDPrice.Price) {
        self.id = usdPrice.id
        self.name = usdPrice.name
        self.usd = usdPrice.usd
        self.eur = nil
        self.tags = usdPrice.tags
    }
    
    init(from allPrice: AllPrice.Price) {
        self.id = allPrice.id
        self.name = allPrice.name
        self.usd = allPrice.price.usd
        self.eur = allPrice.price.eur
        self.tags = allPrice.tags
    }
}
