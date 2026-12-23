//
//  ProductListViewController.swift
//  ExpiryTracker
//

import Combine
import SnapKit
import UIKit

final class ProductListViewController: UIViewController {
    private let viewModel: ProductListViewModel
    private let pinStore: PINStoring
    private let tableView = UITableView()
    private let emptyLabel = UILabel()
    private lazy var dataSource = makeDataSource()
    private var cancellables = Set<AnyCancellable>()

    init(viewModel: ProductListViewModel, pinStore: PINStoring) {
        self.viewModel = viewModel
        self.pinStore = pinStore
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = String(localized: "list.title")
        view.backgroundColor = .systemBackground
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .add,
            target: self,
            action: #selector(addTapped)
        )
        updateLockButton()

        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        tableView.dataSource = dataSource
        tableView.delegate = self

        emptyLabel.text = String(localized: "list.empty")
        emptyLabel.textColor = .secondaryLabel
        emptyLabel.textAlignment = .center
        emptyLabel.numberOfLines = 0
        view.addSubview(emptyLabel)
        emptyLabel.snp.makeConstraints { make in
            make.centerY.equalToSuperview()
            make.leading.trailing.equalToSuperview().inset(32)
        }

        bind()
    }

    private func bind() {
        viewModel.$products
            .sink { [weak self] products in
                self?.show(products)
            }
            .store(in: &cancellables)
    }

    private func show(_ products: [Product]) {
        emptyLabel.isHidden = !products.isEmpty
        var snapshot = NSDiffableDataSourceSnapshot<Int, Product>()
        snapshot.appendSections([0])
        snapshot.appendItems(products)
        dataSource.apply(snapshot, animatingDifferences: view.window != nil)
    }

    private func makeDataSource() -> ProductDataSource {
        let dataSource = ProductDataSource(tableView: tableView) { [weak self] tableView, indexPath, product in
            let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
            var content = UIListContentConfiguration.subtitleCell()
            content.text = product.name
            content.secondaryText = product.expiryDate.formatted(date: .long, time: .omitted)
            if self?.viewModel.isExpired(product) == true {
                content.secondaryTextProperties.color = .systemRed
            }
            cell.contentConfiguration = content
            return cell
        }
        dataSource.onDelete = { [weak self] product in
            self?.viewModel.delete(product)
        }
        return dataSource
    }

    private func updateLockButton() {
        let isLocked = pinStore.readPIN() != nil
        let button = UIBarButtonItem(
            image: UIImage(systemName: isLocked ? "lock.fill" : "lock.open"),
            style: .plain,
            target: self,
            action: #selector(lockTapped)
        )
        button.accessibilityLabel = String(localized: isLocked ? "pin.turnOff" : "pin.turnOn")
        navigationItem.leftBarButtonItem = button
    }

    @objc private func lockTapped() {
        if pinStore.readPIN() == nil {
            createPIN()
        } else {
            confirmTurningOffPIN()
        }
    }

    private func createPIN() {
        let pinVC = PINViewController(mode: .create, store: pinStore)
        pinVC.onSuccess = { [weak self] in
            self?.updateLockButton()
            self?.dismiss(animated: true)
        }
        present(UINavigationController(rootViewController: pinVC), animated: true)
    }

    private func confirmTurningOffPIN() {
        let alert = UIAlertController(title: String(localized: "pin.turnOff"), message: nil, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: String(localized: "common.cancel"), style: .cancel))
        alert.addAction(UIAlertAction(title: String(localized: "pin.turnOff"), style: .destructive) { [weak self] _ in
            self?.pinStore.deletePIN()
            self?.updateLockButton()
        })
        present(alert, animated: true)
    }

    @objc private func addTapped() {
        showForm(for: nil) { [weak self] product in
            self?.viewModel.add(product)
        }
    }

    private func showForm(for product: Product?, onSave: @escaping (Product) -> Void) {
        let formViewModel = AddProductViewModel(lookup: ProductLookupService(), product: product)
        let formVC = AddProductViewController(viewModel: formViewModel)
        formVC.onSave = onSave
        present(UINavigationController(rootViewController: formVC), animated: true)
    }
}

extension ProductListViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard let product = dataSource.itemIdentifier(for: indexPath) else { return }
        showForm(for: product) { [weak self] updated in
            self?.viewModel.update(updated)
        }
    }
}

private final class ProductDataSource: UITableViewDiffableDataSource<Int, Product> {
    var onDelete: ((Product) -> Void)?

    override func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        true
    }

    override func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        guard editingStyle == .delete, let product = itemIdentifier(for: indexPath) else { return }
        onDelete?(product)
    }
}
