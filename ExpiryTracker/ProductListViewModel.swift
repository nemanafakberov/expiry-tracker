//
//  ProductListViewModel.swift
//  ExpiryTracker
//

import Combine
import Foundation

final class ProductListViewModel {
    @Published private(set) var products: [Product] = []
    private let store: ProductStoring

    init(store: ProductStoring) {
        self.store = store
        products = sorted(store.load())
    }

    func add(_ product: Product) {
        replaceAll(with: products + [product])
    }

    func update(_ product: Product) {
        replaceAll(with: products.map { $0.id == product.id ? product : $0 })
    }

    func delete(_ product: Product) {
        replaceAll(with: products.filter { $0.id != product.id })
    }

    func isExpired(_ product: Product, now: Date = Date()) -> Bool {
        Calendar.current.startOfDay(for: product.expiryDate) < Calendar.current.startOfDay(for: now)
    }

    private func replaceAll(with newProducts: [Product]) {
        products = sorted(newProducts)
        store.save(products)
    }

    private func sorted(_ items: [Product]) -> [Product] {
        items.sorted { $0.expiryDate < $1.expiryDate }
    }
}
