//
//  ProductListViewController.swift
//  ExpiryTracker
//

import Combine
import SnapKit
import UIKit

final class ProductListViewController: UIViewController {
    private let viewModel: ProductListViewModel
    private let tableView = UITableView()
    private lazy var dataSource = makeDataSource()
    private var cancellables = Set<AnyCancellable>()

    init(viewModel: ProductListViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Продукты"
        view.backgroundColor = .systemBackground
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .add,
            target: self,
            action: #selector(addTapped)
        )

        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        tableView.dataSource = dataSource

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

    @objc private func addTapped() {
        let addVC = AddProductViewController(viewModel: AddProductViewModel(lookup: ProductLookupService()))
        addVC.onSave = { [weak self] product in
            self?.viewModel.add(product)
        }
        present(UINavigationController(rootViewController: addVC), animated: true)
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
