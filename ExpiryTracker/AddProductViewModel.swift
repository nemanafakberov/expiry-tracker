//
//  AddProductViewModel.swift
//  ExpiryTracker
//

import Combine
import Foundation

final class AddProductViewModel {
    @Published var name = ""
    @Published private(set) var isSearching = false
    @Published private(set) var errorMessage: String?
    var expiryDate = Date()
    let isEditing: Bool
    private let productID: UUID
    private let lookup: ProductLookingUp

    init(lookup: ProductLookingUp, product: Product? = nil) {
        self.lookup = lookup
        isEditing = product != nil
        productID = product?.id ?? UUID()
        name = product?.name ?? ""
        expiryDate = product?.expiryDate ?? Date()
    }

    func search(barcode: String) {
        let code = barcode.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !code.isEmpty, code.allSatisfy({ $0.isASCII && $0.isNumber }), !isSearching else {
            if !isSearching { errorMessage = String(localized: "error.digits") }
            return
        }
        isSearching = true
        errorMessage = nil
        lookup.findName(barcode: code) { [weak self] result in
            guard let self else { return }
            isSearching = false
            switch result {
            case .success(let found):
                name = found
            case .failure(.notFound):
                errorMessage = String(localized: "error.notFound")
            case .failure(.network):
                errorMessage = String(localized: "error.network")
            }
        }
    }

    var canSave: AnyPublisher<Bool, Never> {
        $name
            .map { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
            .removeDuplicates()
            .eraseToAnyPublisher()
    }

    func makeProduct() -> Product? {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        return Product(id: productID, name: trimmed, expiryDate: expiryDate)
    }
}
