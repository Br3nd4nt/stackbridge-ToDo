//
//  TaskTableViewCell.swift
//  ToDo
//
//  Created by br3nd4nt on 17.08.2026.
//

import UIKit

final class TaskTableViewCell: UITableViewCell {
    // MARK: - Reuse Identifier
    static let reuseIdentifier = "TaskTableViewCell"

    // MARK: - Properties
    var onToggleCompletion: (() -> Void)?

    private let completionButton: UIButton = {
        let button = UIButton(type: .system)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.tintColor = AppColors.accent
        return button
    }()

    private let contentStackView: UIStackView = {
        let stack = UIStackView()
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.spacing = 6
        stack.alignment = .fill
        stack.distribution = .fill
        return stack
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 16, weight: .medium)
        label.numberOfLines = 0
        return label
    }()

    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 12, weight: .regular)
        label.textColor = .secondaryLabel
        label.numberOfLines = 2
        return label
    }()

    private let dateLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.font = .systemFont(ofSize: 12, weight: .regular)
        label.textColor = .tertiaryLabel
        return label
    }()

    // MARK: - Initializer
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupViews()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Lifecycle
    override func prepareForReuse() {
        super.prepareForReuse()
        titleLabel.attributedText = nil
        titleLabel.text = nil
        descriptionLabel.text = nil
        descriptionLabel.isHidden = false
        dateLabel.text = nil
        onToggleCompletion = nil
    }

    // MARK: - Configuration
    func configure(with task: TaskItem) {
        if task.isCompleted {
            let config = UIImage.SymbolConfiguration(pointSize: 22, weight: .regular)
            let image = UIImage(systemName: "checkmark.circle", withConfiguration: config)
            completionButton.setImage(image, for: .normal)
            completionButton.tintColor = AppColors.accent

            let attributeString = NSMutableAttributedString(string: task.title)
            attributeString.addAttribute(
                .strikethroughStyle,
                value: NSUnderlineStyle.single.rawValue,
                range: NSRange(location: 0, length: attributeString.length)
            )
            attributeString.addAttribute(
                .foregroundColor,
                value: UIColor.secondaryLabel,
                range: NSRange(location: 0, length: attributeString.length)
            )
            titleLabel.attributedText = attributeString
        } else {
            let config = UIImage.SymbolConfiguration(pointSize: 22, weight: .regular)
            let image = UIImage(systemName: "circle", withConfiguration: config)
            completionButton.setImage(image, for: .normal)
            completionButton.tintColor = .tertiaryLabel

            titleLabel.attributedText = nil
            titleLabel.text = task.title
            titleLabel.textColor = .label
        }

        if let desc = task.taskDescription, !desc.isEmpty {
            descriptionLabel.text = desc
            descriptionLabel.isHidden = false
        } else {
            descriptionLabel.text = nil
            descriptionLabel.isHidden = true
        }

        dateLabel.text = task.createdAt.formattedTaskDate
    }

    // MARK: - Private Methods
    private func setupViews() {
        backgroundColor = .clear
        selectionStyle = .none

        contentView.addSubview(completionButton)
        contentView.addSubview(contentStackView)

        contentStackView.addArrangedSubview(titleLabel)
        contentStackView.addArrangedSubview(descriptionLabel)
        contentStackView.addArrangedSubview(dateLabel)

        completionButton.addTarget(self, action: #selector(didTapCompletionButton), for: .touchUpInside)

        NSLayoutConstraint.activate([
            completionButton.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            completionButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            completionButton.widthAnchor.constraint(equalToConstant: 28),
            completionButton.heightAnchor.constraint(equalToConstant: 28),

            contentStackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            contentStackView.leadingAnchor.constraint(equalTo: completionButton.trailingAnchor, constant: 12),
            contentStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            contentStackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])
    }

    @objc private func didTapCompletionButton() {
        onToggleCompletion?()
    }
}
