import UIKit

final class MovieCell: UICollectionViewCell {
    static let identifier = "MovieCell"

    private let posterImageView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        iv.backgroundColor = .systemGray5
        return iv
    }()

    private let gradientLayer: CAGradientLayer = {
        let g = CAGradientLayer()
        g.colors = [UIColor.clear.cgColor, UIColor.black.withAlphaComponent(0.75).cgColor]
        g.locations = [0.5, 1.0]
        return g
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 13, weight: .semibold)
        label.textColor = .white
        label.numberOfLines = 2
        return label
    }()

    private let ratingBadge: UIView = {
        let v = UIView()
        v.backgroundColor = UIColor.black.withAlphaComponent(0.55)
        v.layer.cornerRadius = 10
        return v
    }()

    private let ratingLabel: UILabel = {
        let label = UILabel()
        label.font = .systemFont(ofSize: 11, weight: .bold)
        label.textColor = .systemYellow
        return label
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setup() {
        layer.cornerRadius = 10
        clipsToBounds = true

        contentView.addSubviews(posterImageView)
        posterImageView.layer.addSublayer(gradientLayer)

        ratingBadge.addSubviews(ratingLabel)
        contentView.addSubviews(titleLabel, ratingBadge)

        NSLayoutConstraint.activate([
            posterImageView.topAnchor.constraint(equalTo: contentView.topAnchor),
            posterImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            posterImageView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            posterImageView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor),

            ratingBadge.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            ratingBadge.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -8),
            ratingBadge.heightAnchor.constraint(equalToConstant: 20),

            ratingLabel.centerYAnchor.constraint(equalTo: ratingBadge.centerYAnchor),
            ratingLabel.leadingAnchor.constraint(equalTo: ratingBadge.leadingAnchor, constant: 6),
            ratingLabel.trailingAnchor.constraint(equalTo: ratingBadge.trailingAnchor, constant: -6),

            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 8),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -8),
            titleLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10)
        ])
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = posterImageView.bounds
    }

    func configure(with movie: Movie) {
        posterImageView.loadPoster(path: movie.posterPath)
        titleLabel.text = movie.title
        ratingLabel.text = "★ \(movie.formattedRating)"
    }
}
