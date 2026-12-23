//
//  AddProductViewModel.swift
//  ExpiryTracker
//

import Combine
import Foundation

final class AddProductViewModel {
    @Published var name = ""
    var expiryDate = Date()

    var canSave: AnyPublisher<Bool, Never> {
        $name
            .map { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
            .removeDuplicates()
            .eraseToAnyPublisher()
    }

    func makeProduct() -> Product? {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        return Product(name: trimmed, expiryDate: expiryDate)
    }
}
