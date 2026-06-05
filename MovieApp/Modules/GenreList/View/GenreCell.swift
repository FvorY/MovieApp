import UIKit

final class GenreCell: UICollectionViewCell {
    static let identifier = "GenreCell"

    private let nameLabel: UILabel = {
        let label = UILabel()
        label.textColor = .white
        label.font = .systemFont(ofSize: 15, weight: .semibold)
        label.textAlignment = .center
        label.numberOfLines = 2
        return label
    }()

    private let iconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = .white
        imageView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            imageView.widthAnchor.constraint(equalToConstant: 28),
            imageView.heightAnchor.constraint(equalToConstant: 28)
        ])
        return imageView
    }()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setup() {
        layer.cornerRadius = 14
        clipsToBounds = true

        let stack = UIStackView(arrangedSubviews: [iconImageView, nameLabel])
        stack.axis = .vertical
        stack.spacing = 6
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            stack.leadingAnchor.constraint(greaterThanOrEqualTo: contentView.leadingAnchor, constant: 8),
            stack.trailingAnchor.constraint(lessThanOrEqualTo: contentView.trailingAnchor, constant: -8)
        ])
    }

    func configure(with genre: Genre, color: UIColor) {
        nameLabel.text = genre.name
        iconImageView.image = UIImage(systemName: Self.iconName(for: genre.id))
        contentView.backgroundColor = color
    }

    private static func iconName(for genreId: Int) -> String {
        switch genreId {
        case 28: return "flame.fill"
        case 12: return "map.fill"
        case 16: return "paintbrush.fill"
        case 35: return "face.smiling.fill"
        case 80: return "lock.fill"
        case 99: return "film.fill"
        case 18: return "theatermasks.fill"
        case 10751: return "house.fill"
        case 14: return "wand.and.stars"
        case 36: return "building.columns.fill"
        case 27: return "moon.fill"
        case 10402: return "music.note"
        case 9648: return "magnifyingglass"
        case 10749: return "heart.fill"
        case 878: return "sparkles"
        case 10770: return "tv.fill"
        case 53: return "bolt.fill"
        case 10752: return "shield.fill"
        case 37: return "sun.max.fill"
        default: return "film"
        }
    }
}
