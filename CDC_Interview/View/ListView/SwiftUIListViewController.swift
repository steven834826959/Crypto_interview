import SwiftUI
import RxSwift

struct CryptoListView: View {
    @StateObject private var viewModel = ListViewModel()
    @FocusState private var isSearching: Bool

    var body: some View {
        ZStack {
            // use a secondary background so grouped list corners are visible
            Color(.secondarySystemBackground)
                .ignoresSafeArea()

            VStack {
                if viewModel.isLoading {
                    // show loading view
                    ProgressView("Loading...")
                        .padding(20)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
                    
                } else {
                    searchBar
                    // content list view
                    List {
                        Section {
                            ForEach(viewModel.filteredItems) { priceItem in
                                NavigationLink(destination: CryptoDetailView(priceItem: priceItem)) {
                                    ItemView(priceItem: priceItem)
                                }
                            }
                        }
                        .headerProminence(.increased)
                    }
                    .listStyle(.insetGrouped)
                    .scrollContentBackground(.hidden)
                    .background(Color(.secondarySystemBackground))
                }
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

    // Search view
    private var searchBar: some View {
        HStack(spacing: 8) {
            HStack(spacing: 6) {
                // add icon
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)

                TextField("Search for a token", text: $viewModel.searchText)
                    .focused($isSearching)
                    .submitLabel(.search)
                    .textInputAutocapitalization(.never)
                    .disableAutocorrection(true)

                
                if !viewModel.searchText.isEmpty {
                    Button {
                        viewModel.searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 12)
            .background(Color(.systemGray6))
            .overlay(
                // add stroke border
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color(.tertiaryLabel), lineWidth: 0.8)
            )
            .cornerRadius(12)

            // add cancel Button
            if isSearching || !viewModel.searchText.isEmpty {
                Button("Cancel") {
                    withAnimation {
                        viewModel.searchText = ""
                        isSearching = false
                    }
                    hideKeyboard()
                }
                .transition(.move(edge: .trailing).combined(with: .opacity))
            }
        }
        .padding(.horizontal)
    }
    
    private func hideKeyboard() {
    #if canImport(UIKit) // now only for iOS, later will enable for watchOS
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    #endif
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
