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
        title = "Новый продукт"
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
            barButtonSystemItem: .save,
            target: self,
            action: #selector(saveTapped)
        )
    }

    private func setupLayout() {
        nameField.placeholder = "Название продукта"
        nameField.borderStyle = .roundedRect
        nameField.addTarget(self, action: #selector(nameChanged), for: .editingChanged)

        datePicker.datePickerMode = .date
        datePicker.preferredDatePickerStyle = .wheels
        datePicker.addTarget(self, action: #selector(dateChanged), for: .valueChanged)

        stack.axis = .vertical
        stack.spacing = 16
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
