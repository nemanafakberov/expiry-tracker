//
//  ProductLookupService.swift
//  ExpiryTracker
//

import Alamofire
import Foundation

nonisolated struct ProductResponse: Decodable, Sendable {
    struct Info: Decodable, Sendable {
        let productName: String?

        enum CodingKeys: String, CodingKey {
            case productName = "product_name"
        }
    }

    let product: Info?
}

enum ProductLookupError: Error {
    case notFound
    case network
}

protocol ProductLookingUp {
    func findName(barcode: String, completion: @escaping (Result<String, ProductLookupError>) -> Void)
}

final class ProductLookupService: ProductLookingUp {
    func findName(barcode: String, completion: @escaping (Result<String, ProductLookupError>) -> Void) {
        let url = "https://world.openfoodfacts.org/api/v2/product/\(barcode).json"
        AF.request(url, parameters: ["fields": "product_name"], headers: [.userAgent("ExpiryTracker/1.0")])
            .validate()
            .responseDecodable(of: ProductResponse.self) { response in
                switch response.result {
                case .success(let body):
                    if let name = body.product?.productName, !name.isEmpty {
                        completion(.success(name))
                    } else {
                        completion(.failure(.notFound))
                    }
                case .failure:
                    completion(.failure(response.response?.statusCode == 404 ? .notFound : .network))
                }
            }
    }
}
