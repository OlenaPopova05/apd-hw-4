import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: windowScene)
        let scenario = ProcessInfo.processInfo.environment["CATINDER_SCENARIO"]
        let service = FixtureCatService(failFirst: scenario == "fail-first")
        let favorites = CatinderApp.favorites
        let discovery = DiscoveryViewController(model: DiscoveryModel(service: service), favorites: favorites)
        let discoveryTab = UINavigationController(rootViewController: discovery)
        discoveryTab.tabBarItem = UITabBarItem(title: "Discovery", image: UIImage(systemName: "cat"), tag: 0)
        discoveryTab.tabBarItem.accessibilityIdentifier = "nav.discovery"

        let favoritesTab = UINavigationController(rootViewController: FavoritesViewController(favorites: favorites))
        favoritesTab.tabBarItem = UITabBarItem(title: "Favorites", image: UIImage(systemName: "heart"), tag: 1)
        favoritesTab.tabBarItem.accessibilityIdentifier = "nav.favorites"

        let tabs = UITabBarController()
        tabs.viewControllers = [discoveryTab, favoritesTab]
        window.rootViewController = tabs
        window.makeKeyAndVisible()
        self.window = window
    }
}
