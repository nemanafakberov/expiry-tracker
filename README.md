# ExpiryTracker

An iOS app that keeps track of when your food expires. Add a product by name or barcode, and the list shows what expires first. Expired dates are red.

<img src="docs/list.png" alt="Product list: an expired date is shown in red" width="300">

## Features

- Product list sorted by expiry date, with swipe to delete
- Tap a product to edit it
- Name lookup by barcode through [Open Food Facts](https://world.openfoodfacts.org)
- Optional 4-digit PIN, stored in Keychain
- English, Russian and Azerbaijani

## Stack

- UIKit, all layout in code with Auto Layout and SnapKit
- MVVM, view models publish state with Combine
- Alamofire and Codable for the network layer
- Products are saved as JSON in the Documents folder

## Running

Requires Xcode 27 and iOS 27. Open `ExpiryTracker.xcodeproj`, wait for the packages to resolve and press Run.
