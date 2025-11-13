import Foundation
import RxSwift
import RxCocoa

class CryptoPriceUseCase {
    static var shared: CryptoPriceUseCase = .init()

    private let disposeBag = DisposeBag()
    private let usdPriceUseCase: USDPriceUseCase
    private let allPriceUseCase: AllPriceUseCase
    private let featureFlagProvider: FeatureFlagProvider
    
    init(usdPriceUseCase: USDPriceUseCase? = nil,
         allPriceUseCase: AllPriceUseCase? = nil,
         featureFlagProvider: FeatureFlagProvider? = nil) {
        let dependency = Dependency.shared
        self.usdPriceUseCase = usdPriceUseCase ?? dependency.resolve(USDPriceUseCase.self) ?? USDPriceUseCase.shared
        self.allPriceUseCase = allPriceUseCase ?? dependency.resolve(AllPriceUseCase.self) ?? AllPriceUseCase.shared
        self.featureFlagProvider = featureFlagProvider ?? dependency.resolve(FeatureFlagProvider.self) ?? FeatureFlagProvider()
    }
    
    func fetchItems() -> Observable<[CryptoPriceItem]> {
        let isSupportEUR = featureFlagProvider.getValue(flag: .supportEUR)
        
        if isSupportEUR {
            return allPriceUseCase.fetchItems()
                .map { prices in
                    prices.map { CryptoPriceItem(from: $0) }
                }
        } else {
            return usdPriceUseCase.fetchItems()
                .map { prices in
                    prices.map { CryptoPriceItem(from: $0) }
                }
        }
    }
    
    func fetchItemsAsync() async throws -> [CryptoPriceItem] {
        let isSupportEUR = featureFlagProvider.getValue(flag: .supportEUR)
        
        if isSupportEUR {
            let prices = try await allPriceUseCase.fetchItemsAsync()
            return prices.map { CryptoPriceItem(from: $0) }
        } else {
            let prices = try await usdPriceUseCase.fetchItemsAsync()
            return prices.map { CryptoPriceItem(from: $0) }
        }
    }
}

