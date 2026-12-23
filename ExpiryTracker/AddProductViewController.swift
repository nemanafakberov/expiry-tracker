//
//  AddProductViewController.swift
//  ExpiryTracker
//
//  Created by Manaf Akberov on 21.10.26.
//

import Combine
import SnapKit
import UIKit

final class AddProductViewController: UIViewController {
    var onSave: ((Product) -> Void)?

    private let viewModel: AddProductViewModel
    private let barcodeField = UITextField()
    private let searchButton = UIButton(configuration: .tinted())
    private let errorLabel = UILabel()
    private let nameField = UITextField()
    private let datePicker = UIDatePicker()
    private let stack = UIStackView()
    private var cancellables = Set<AnyCancellable>()

    init(viewModel: AddProductViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = String(localized: viewModel.isEditing ? "edit.title" : "add.title")
        setupNavigation()
        setupLayout()
        bind()
    }

    private func setupNavigation() {
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .cancel,
            target: self,
            action: #selector(cancelTapped)
        )
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: String(localized: "common.save"),
            style: .prominent,
            target: self,
            action: #selector(saveTapped)
        )
    }

    private func setupLayout() {
        nameField.placeholder = String(localized: "add.name")
        nameField.borderStyle = .roundedRect
        nameField.addTarget(self, action: #selector(nameChanged), for: .editingChanged)

        datePicker.datePickerMode = .date
        datePicker.preferredDatePickerStyle = .wheels
        datePicker.date = viewModel.expiryDate
        datePicker.addTarget(self, action: #selector(dateChanged), for: .valueChanged)

        barcodeField.placeholder = String(localized: "add.barcode")
        barcodeField.borderStyle = .roundedRect
        barcodeField.keyboardType = .numberPad

        searchButton.setTitle(String(localized: "add.find"), for: .normal)
        searchButton.addTarget(self, action: #selector(searchTapped), for: .touchUpInside)
        searchButton.setContentHuggingPriority(.required, for: .horizontal)
        searchButton.setContentCompressionResistancePriority(.required, for: .horizontal)

        errorLabel.textColor = .systemRed
        errorLabel.font = .preferredFont(forTextStyle: .footnote)
        errorLabel.numberOfLines = 0

        let barcodeRow = UIStackView(arrangedSubviews: [barcodeField, searchButton])
        barcodeRow.spacing = 8

        stack.axis = .vertical
        stack.spacing = 16
        stack.addArrangedSubview(barcodeRow)
        stack.addArrangedSubview(errorLabel)
        stack.addArrangedSubview(nameField)
        stack.addArrangedSubview(datePicker)
        view.addSubview(stack)
        stack.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(16)
            make.leading.trailing.equalToSuperview().inset(16)
        }
    }

    private func bind() {
        viewModel.canSave
            .sink { [weak self] canSave in
                self?.navigationItem.rightBarButtonItem?.isEnabled = canSave
            }
            .store(in: &cancellables)

        viewModel.$name
            .sink { [weak self] name in
                guard self?.nameField.text != name else { return }
                self?.nameField.text = name
            }
            .store(in: &cancellables)

        viewModel.$isSearching
            .sink { [weak self] isSearching in
                self?.searchButton.isEnabled = !isSearching
                self?.searchButton.configuration?.showsActivityIndicator = isSearching
            }
            .store(in: &cancellables)

        viewModel.$errorMessage
            .sink { [weak self] message in
                self?.errorLabel.text = message
                self?.errorLabel.isHidden = message == nil
            }
            .store(in: &cancellables)
    }

    @objc private func searchTapped() {
        view.endEditing(true)
        viewModel.search(barcode: barcodeField.text ?? "")
    }

    @objc private func nameChanged() {
        viewModel.name = nameField.text ?? ""
    }

    @objc private func dateChanged() {
        viewModel.expiryDate = datePicker.date
    }

    @objc private func cancelTapped() {
        dismiss(animated: true)
    }

    @objc private func saveTapped() {
        guard let product = viewModel.makeProduct() else { return }
        onSave?(product)
        dismiss(animated: true)
    }
}
