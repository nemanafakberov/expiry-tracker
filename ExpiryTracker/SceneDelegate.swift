//
//  SceneDelegate.swift
//  ExpiryTracker
//
//  Created by Manaf Akberov on 10.10.26.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    private var lockWindow: UIWindow?
    private let pinStore = KeychainStore()

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }
        let viewModel = ProductListViewModel(store: ProductStore())
        let list = ProductListViewController(viewModel: viewModel, pinStore: pinStore)
        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = UINavigationController(rootViewController: list)
        window.makeKeyAndVisible()
        self.window = window
        lock(windowScene)
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        guard let windowScene = scene as? UIWindowScene else { return }
        lock(windowScene)
    }

    private func lock(_ windowScene: UIWindowScene) {
        guard lockWindow == nil, pinStore.readPIN() != nil else { return }
        let pinVC = PINViewController(mode: .unlock, store: pinStore)
        pinVC.onSuccess = { [weak self] in
            self?.lockWindow = nil
            self?.window?.makeKeyAndVisible()
        }
        let lockWindow = UIWindow(windowScene: windowScene)
        lockWindow.windowLevel = .alert + 1
        lockWindow.rootViewController = pinVC
        lockWindow.makeKeyAndVisible()
        self.lockWindow = lockWindow
    }
}
