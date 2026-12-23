//
//  ProductViewModelTests.swift
//  ExpiryTrackerTests
//

import Foundation
import Testing
@testable import ExpiryTracker

private final class MemoryStore: ProductStoring {
    var products: [Product] = []

    func load() -> [Product] { products }
    func save(_ products: [Product]) { self.products = products }
}

private final class StubLookup: ProductLookingUp {
    let result: Result<String, ProductLookupError>

    init(_ result: Result<String, ProductLookupError>) {
        self.result = result
    }

    func findName(barcode: String, completion: @escaping (Result<String, ProductLookupError>) -> Void) {
        completion(result)
    }
}

@MainActor
struct ProductViewModelTests {
    private let day: TimeInterval = 60 * 60 * 24

    @Test func productsAreSortedByExpiryDate() {
        let store = MemoryStore()
        let viewModel = ProductListViewModel(store: store)

        viewModel.add(Product(name: "Cheese", expiryDate: .now + 5 * day))
        viewModel.add(Product(name: "Milk", expiryDate: .now + day))

        #expect(store.products.map(\.name) == ["Milk", "Cheese"])
    }

    @Test func updateReplacesProductWithSameID() {
        let store = MemoryStore()
        let viewModel = ProductListViewModel(store: store)
        var product = Product(name: "Milk", expiryDate: .now)
        viewModel.add(product)

        product.name = "Kefir"
        viewModel.update(product)

        #expect(store.products.map(\.name) == ["Kefir"])
    }

    @Test func deleteRemovesProduct() {
        let store = MemoryStore()
        let viewModel = ProductListViewModel(store: store)
        let product = Product(name: "Milk", expiryDate: .now)
        viewModel.add(product)

        viewModel.delete(product)

        #expect(store.products.isEmpty)
    }

    @Test func productExpiresTheDayAfterItsDate() {
        let viewModel = ProductListViewModel(store: MemoryStore())

        #expect(viewModel.isExpired(Product(name: "Old", expiryDate: .now - day)))
        #expect(!viewModel.isExpired(Product(name: "Today", expiryDate: .now)))
    }

    @Test func emptyNameCannotBeSaved() {
        let viewModel = AddProductViewModel(lookup: StubLookup(.success("")))
        viewModel.name = "   "

        #expect(viewModel.makeProduct() == nil)
    }

    @Test func editingKeepsProductID() {
        let product = Product(name: "Milk", expiryDate: .now)
        let viewModel = AddProductViewModel(lookup: StubLookup(.success("")), product: product)

        #expect(viewModel.makeProduct()?.id == product.id)
    }

    @Test func foundBarcodeFillsName() {
        let viewModel = AddProductViewModel(lookup: StubLookup(.success("Nutella")))

        viewModel.search(barcode: "3017620422003")

        #expect(viewModel.name == "Nutella")
        #expect(viewModel.errorMessage == nil)
    }

    @Test func failedSearchShowsError() {
        let viewModel = AddProductViewModel(lookup: StubLookup(.failure(.network)))

        viewModel.search(barcode: "123")

        #expect(viewModel.errorMessage != nil)
        #expect(!viewModel.isSearching)
    }
}
