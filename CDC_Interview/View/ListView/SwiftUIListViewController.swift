import SwiftUI
import RxSwift

struct CryptoListView: View {
    @StateObject private var viewModel = ListViewModel()
    @State private var hasLoadedData: Bool = false

    var body: some View {
        VStack {
            if viewModel.isLoading {
                // show loading view
                ProgressView("Loading...")
                    .padding(20)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 12))
            } else {
                TextField("Search for a token", text: $viewModel.searchText)
                    .padding(8)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                List(viewModel.filteredItems) { priceItem in
                    NavigationLink(destination: CryptoDetailView(priceItem: priceItem)) {
                        ItemView(priceItem: priceItem)
                    }
                }
                .listStyle(.plain)
            }
        }
        .onlyOnceTask {
            await viewModel.fetchItems()
        }
        .onChange(of: viewModel.featureFlagChanged) { _ in
            Task {
                await viewModel.fetchItems()
            }
        }
        .navigationTitle("Price List")
    }
}

// MARK: Crypto Item cell view
struct ItemView: View {
    private let formatter = CryptoFormatter.shared
    let priceItem: CryptoPriceItem

    var body: some View {
        VStack(alignment: .leading) {
            Text(priceItem.name)
                .font(.headline)
            VStack(alignment: .leading) {
                Text("USD: \(formatter.format(value: priceItem.usd))")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                if let eur = priceItem.eur {
                    Text("EUR: \(formatter.format(value: eur))")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
        }
    }
}

@MainActor
class ListViewModel: ObservableObject {
    @Published var searchText: String = "" {
        didSet {
            filterItems()
        }
    }
    @Published var displayItems: [CryptoPriceItem] = [] {
        didSet {
            filterItems()
        }
    }
    @Published var filteredItems: [CryptoPriceItem] = []
    @Published var featureFlagChanged: Bool = false
    @Published var isLoading: Bool = false

    private let dependency: Dependency = .shared
    private let useCase: CryptoPriceUseCase
    private let featureFlagProvider: FeatureFlagProvider
    private var disposeBag = DisposeBag()

    init() {
        self.featureFlagProvider = dependency.resolve(FeatureFlagProvider.self)!
        self.useCase = dependency.resolve(CryptoPriceUseCase.self) ?? CryptoPriceUseCase.shared
        
        // Observe feature flag changes
        featureFlagProvider.observeFlagValue(flag: .supportEUR)
            .skip(1) // Skip initial value
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] _ in
                self?.featureFlagChanged.toggle()
            })
            .disposed(by: disposeBag)
    }

    func fetchItems() async {
        isLoading = true
        // finished loading
        defer { isLoading = false }

        do {
            let items = try await useCase.fetchItemsAsync()
            displayItems = items
        } catch {
            displayItems = []
        }
    }
    
    private func filterItems() {
        if searchText.isEmpty {
            filteredItems = displayItems
        } else {
            let searchLower = searchText.lowercased()
            filteredItems = displayItems.filter { item in
                item.name.lowercased().contains(searchLower)
            }
        }
    }
}

// MARK: only operate once
struct OnlyOnceTaskModifier: ViewModifier {
    // initial is false
    @State private var didAppear = false
    
    // add a closure to receive load action
    private let action: @Sendable () async -> Void
    
    init(action: @escaping @Sendable () async -> Void) {
        self.action = action
    }
    
    func body(content: Content) -> some View {
        content
            .task {
                if !didAppear {
                    await action()
                    didAppear = true
                }
            }
    }
}
extension View {
    func onlyOnceTask(perform action: @escaping @Sendable () async -> Void) -> some View {
        self.modifier(OnlyOnceTaskModifier(action: action))
    }
}


#Preview {
    CryptoListView()
}
