//
//  KeychainStore.swift
//  ExpiryTracker
//

import Foundation
import Security

protocol PINStoring {
    func readPIN() -> String?
    @discardableResult func savePIN(_ pin: String) -> Bool
    func deletePIN()
}

final class KeychainStore: PINStoring {
    private let query: [String: Any] = [
        kSecClass as String: kSecClassGenericPassword,
        kSecAttrService as String: "nemanaf.ExpiryTracker",
        kSecAttrAccount as String: "pin"
    ]

    func readPIN() -> String? {
        var search = query
        search[kSecReturnData as String] = true
        search[kSecMatchLimit as String] = kSecMatchLimitOne

        var result: AnyObject?
        guard SecItemCopyMatching(search as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data else { return nil }
        return String(data: data, encoding: .utf8)
    }

    @discardableResult
    func savePIN(_ pin: String) -> Bool {
        deletePIN()
        var item = query
        item[kSecValueData as String] = Data(pin.utf8)
        item[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        return SecItemAdd(item as CFDictionary, nil) == errSecSuccess
    }

    func deletePIN() {
        SecItemDelete(query as CFDictionary)
    }
}
