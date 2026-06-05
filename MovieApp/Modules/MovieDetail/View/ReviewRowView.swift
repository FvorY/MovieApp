import UIKit

final class ReviewRowView: UIView {
    private let avatarImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.layer.cornerRadius = 20
        iv.backgroundColor = .systemGray4
        iv.image = UIImage(systemName: "person.circle.fill")
        iv.tintColor = .systemGray2
        return iv
    }()

    private let authorLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14, weight: .semibold)
        return label
    }()

    private let ratingLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 12, weight: .medium)
        label.textColor = .systemYellow
        return label
    }()

    private let dateLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 11)
        label.textColor = .secondaryLabel
        return label
    }()

    private let contentLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 14)
        label.numberOfLines = 0
        label.textColor = .label
        return label
    }()

    init(review: Review) {
        super.init(frame: .zero)
        setup()
        configure(with: review)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setup() {
        let headerStack = UIStackView(arrangedSubviews: [authorLabel, ratingLabel, dateLabel])
        headerStack.axis = .vertical
        headerStack.spacing = 2

        let topStack = UIStackView(arrangedSubviews: [avatarImageView, headerStack])
        topStack.axis = .horizontal
        topStack.spacing = 12
        topStack.alignment = .center

        let mainStack = UIStackView(arrangedSubviews: [topStack, contentLabel])
        mainStack.axis = .vertical
        mainStack.spacing = 10

        addSubviews(mainStack)
        NSLayoutConstraint.activate([
            avatarImageView.widthAnchor.constraint(equalToConstant: 40),
            avatarImageView.heightAnchor.constraint(equalToConstant: 40),
            mainStack.topAnchor.constraint(equalTo: topAnchor, constant: 12),
            mainStack.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            mainStack.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            mainStack.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -12)
        ])
    }

    private func configure(with review: Review) {
        avatarImageView.loadProfile(path: review.authorDetails.avatarPath)
        authorLabel.text = review.authorDetails.name?.isEmpty == false ? review.authorDetails.name : review.author
        if let rating = review.authorDetails.rating {
            ratingLabel.text = "★ \(String(format: "%.1f", rating))"
            ratingLabel.isHidden = false
        } else {
            ratingLabel.isHidden = true
        }
        dateLabel.text = review.formattedDate
        contentLabel.text = review.content
    }
}
