
import UIKit
import RxSwift
import RxCocoa
import SwiftUI

typealias SettingViewController = UIHostingController<SettingView>


struct SettingView: View {
    @StateObject var viewModel: SettingModel = .init()
    
    var body: some View {
        Form {
            Section(header: Text("Feature Flags")) {
                Toggle(isOn: $viewModel.supportEUR) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Support EUR Pricing")
                        Text("Turn on to show EUR & USD prices.")
                            .font(.footnote)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .navigationTitle("Settings")
    }
    
}

class SettingModel: ObservableObject {
    @Published var supportEUR: Bool = false {
        didSet {
            featureFlagProvider.update(flag: .supportEUR, newValue: supportEUR)
        }
    }
    
    let featureFlagProvider: FeatureFlagProvider
    
    init() {
        self.featureFlagProvider = Dependency.shared.resolve(FeatureFlagProvider.self)!
        self.supportEUR = self.featureFlagProvider.getValue(flag: .supportEUR)
    }
}

#Preview {
    SettingView(viewModel: .init())
}
