//
//  TaskListBottomBarView.swift
//  ToDo
//
//  Created by br3nd4nt on 17.08.2026.
//

import UIKit

final class TaskListBottomBarView: UIView {
    // MARK: - Properties
    var onTapCreateTask: (() -> Void)?

    private let blurEffectView: UIVisualEffectView = {
        let blur = UIBlurEffect(style: .systemMaterial)
        let view = UIVisualEffectView(effect: blur)
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()

    private let countLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 12, weight: .regular)
        label.textColor = .secondaryLabel
        label.textAlignment = .center
        return label
    }()

    private let createTaskButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        let config = UIImage.SymbolConfiguration(pointSize: 22, weight: .medium)
        let image = UIImage(systemName: "square.and.pencil", withConfiguration: config)
        button.setImage(image, for: .normal)
        button.tintColor = AppColors.accent
        return button
    }()

    private let topSeparator: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.backgroundColor = .separator
        return view
    }()

    // MARK: - Initializer
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupViews()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Public Methods
    func updateCount(_ text: String) {
        countLabel.text = text
    }

    // MARK: - Private Methods
    private func setupViews() {
        addSubview(blurEffectView)
        addSubview(topSeparator)
        addSubview(countLabel)
        addSubview(createTaskButton)

        createTaskButton.addTarget(self, action: #selector(didTapCreateButton), for: .touchUpInside)

        NSLayoutConstraint.activate([
            blurEffectView.topAnchor.constraint(equalTo: topAnchor),
            blurEffectView.leadingAnchor.constraint(equalTo: leadingAnchor),
            blurEffectView.trailingAnchor.constraint(equalTo: trailingAnchor),
            blurEffectView.bottomAnchor.constraint(equalTo: bottomAnchor),

            topSeparator.topAnchor.constraint(equalTo: topAnchor),
            topSeparator.leadingAnchor.constraint(equalTo: leadingAnchor),
            topSeparator.trailingAnchor.constraint(equalTo: trailingAnchor),
            topSeparator.heightAnchor.constraint(equalToConstant: 0.5),

            countLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            countLabel.topAnchor.constraint(equalTo: topAnchor, constant: 14),

            createTaskButton.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -20),
            createTaskButton.centerYAnchor.constraint(equalTo: countLabel.centerYAnchor),
            createTaskButton.widthAnchor.constraint(equalToConstant: 44),
            createTaskButton.heightAnchor.constraint(equalToConstant: 44)
        ])
    }

    @objc private func didTapCreateButton() {
        onTapCreateTask?()
    }
}
