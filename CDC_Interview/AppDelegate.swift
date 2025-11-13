
import UIKit

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Override point for customization after application launch.
        
        Dependency.shared.register(USDPriceUseCase.self) { resolver in
            return USDPriceUseCase()
        }
        
        Dependency.shared.register(AllPriceUseCase.self) { resolver in
            return AllPriceUseCase()
        }
        
        Dependency.shared.register(FeatureFlagProvider.self) { resolver in
            return FeatureFlagProvider()
        }
        
        // both the list and the details can obtain the same use case through dependency injection (makes it easier to replace dependencies in unit tests).
        Dependency.shared.register(CryptoPriceUseCase.self) { resolver in
            let usdUseCase = resolver.resolve(USDPriceUseCase.self)!
            let allUseCase = resolver.resolve(AllPriceUseCase.self)!
            let featureFlagProvider = resolver.resolve(FeatureFlagProvider.self)!
            return CryptoPriceUseCase(usdPriceUseCase: usdUseCase, allPriceUseCase: allUseCase, featureFlagProvider: featureFlagProvider)
        }
        
        return true
    }

    // MARK: UISceneSession Lifecycle

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        // Called when a new scene session is being created.
        // Use this method to select a configuration to create the new scene with.
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        // Called when the user discards a scene session.
        // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
        // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
    }
}

