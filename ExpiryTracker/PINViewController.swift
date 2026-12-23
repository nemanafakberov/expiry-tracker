//
//  PINViewController.swift
//  ExpiryTracker
//

import SnapKit
import UIKit

final class PINViewController: UIViewController {
    enum Mode {
        case create
        case unlock
    }

    var onSuccess: (() -> Void)?

    private let mode: Mode
    private let store: PINStoring
    private let titleLabel = UILabel()
    private let pinField = UITextField()
    private let errorLabel = UILabel()

    init(mode: Mode, store: PINStoring) {
        self.mode = mode
        self.store = store
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        setupLayout()
        if mode == .create {
            navigationItem.leftBarButtonItem = UIBarButtonItem(
                barButtonSystemItem: .cancel,
                target: self,
                action: #selector(cancelTapped)
            )
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        pinField.becomeFirstResponder()
    }

    private func setupLayout() {
        titleLabel.text = mode == .create ? String(localized: "pin.create") : String(localized: "pin.enter")
        titleLabel.font = .preferredFont(forTextStyle: .title2)
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0

        pinField.isSecureTextEntry = true
        pinField.keyboardType = .numberPad
        pinField.textAlignment = .center
        pinField.borderStyle = .roundedRect
        pinField.addTarget(self, action: #selector(pinChanged), for: .editingChanged)

        errorLabel.textColor = .systemRed
        errorLabel.textAlignment = .center
        errorLabel.numberOfLines = 0

        let stack = UIStackView(arrangedSubviews: [titleLabel, pinField, errorLabel])
        stack.axis = .vertical
        stack.spacing = 16
        view.addSubview(stack)
        stack.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(48)
            make.leading.trailing.equalToSuperview().inset(48)
        }
    }

    @objc private func pinChanged() {
        guard let pin = pinField.text, pin.count >= 4 else { return }
        pinField.text = ""
        let entered = String(pin.prefix(4))

        switch mode {
        case .create:
            if store.savePIN(entered) {
                onSuccess?()
            } else {
                errorLabel.text = String(localized: "pin.saveFailed")
            }
        case .unlock:
            if entered == store.readPIN() {
                onSuccess?()
            } else {
                errorLabel.text = String(localized: "pin.wrong")
            }
        }
    }

    @objc private func cancelTapped() {
        dismiss(animated: true)
    }
}
