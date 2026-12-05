import UIKit

@main
final class CatinderApp: UIResponder, UIApplicationDelegate {
    static let favorites = FavoritesStore(reset: ProcessInfo.processInfo.environment["CATINDER_RESET"] == "1")

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        if ProcessInfo.processInfo.environment["CATINDER_RESET"] == "1" {
            DiscoveryModel.resetBreed()
        }
        return true
    }

    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        let configuration = UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
        configuration.delegateClass = SceneDelegate.self
        return configuration
    }
}
