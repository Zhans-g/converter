//
//  ViewController.swift
//  Converter
//
//  Created by Zhanserik Aldibay on 05.02.2026.
//

import UIKit
import Combine

class ViewController: UIViewController {
    
    private let viewModel = ViewModel()
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - UI Elements
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Temperature Converter"
        label.font = .systemFont(ofSize: 28, weight: .bold)
        label.textAlignment = .center
        return label
    }()
    
    private let celsiusTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Celsius"
        tf.font = .systemFont(ofSize: 32, weight: .medium)
        tf.textAlignment = .center
        tf.borderStyle = .roundedRect
        tf.keyboardType = .decimalPad
        return tf
    }()
    
    private let fahrenheitTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Fahrenheit"
        tf.font = .systemFont(ofSize: 32, weight: .medium)
        tf.textAlignment = .center
        tf.borderStyle = .roundedRect
        tf.isEnabled = false
        tf.backgroundColor = .secondarySystemBackground
        return tf
    } ()
    
    private let resetButton: UIButton = {
        var config = UIButton.Configuration.filled()
        config.title = "Reset"
        config.baseBackgroundColor = .systemBlue
        config.cornerStyle = .capsule
        
        let button = UIButton(configuration: config)
        return button
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupLayout()
        setupBindings()
    }
    
    private func setupLayout() {
        let stackView = UIStackView(arrangedSubviews: [titleLabel, celsiusTextField, fahrenheitTextField, resetButton])
        stackView.axis = .vertical
        stackView.spacing = 25
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            stackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stackView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 60),
            stackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            stackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            celsiusTextField.heightAnchor.constraint(equalToConstant: 60),
            fahrenheitTextField.heightAnchor.constraint(equalToConstant: 60),
            resetButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
    
    private func setupBindings() {
        NotificationCenter.default.publisher(for: UITextField.textDidChangeNotification, object: celsiusTextField)
            .compactMap { ($0.object as? UITextField)?.text }
            .assign(to: \.celsiusInput, on: viewModel)
            .store(in: &cancellables)
                viewModel.$fahrenheitOutput
            .receive(on: RunLoop.main)
            .map { $0 as String? }
            .assign(to: \.text, on: fahrenheitTextField)
            .store(in: &cancellables)
        
        viewModel.$celsiusInput
            .receive(on: RunLoop.main)
            .map { $0 as String? }
            .assign(to: \.text, on: celsiusTextField)
            .store(in: &cancellables)
        
        viewModel.$backgroundColor
            .receive(on: RunLoop.main)
            .sink { [weak self] color in
                UIView.animate(withDuration: 0.4) {
                    self?.view.backgroundColor = color
                }
            }
            .store(in: &cancellables)
        
        resetButton.addTarget(self, action: #selector(handleReset), for: .touchUpInside)
    }
    
    @objc private func handleReset() {
        viewModel.reset()
        view.endEditing(true)
    }
}
