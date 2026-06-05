import UIKit
import SDWebImage

extension UIImageView {
    func loadPoster(path: String?) {
        backgroundColor = .systemGray5
        contentMode = .scaleAspectFill
        image = nil

        guard let path else { return }
        let url = URL(string: AppConstants.imageBaseURL + path)
        sd_setImage(with: url, placeholderImage: nil) { [weak self] image, _, _, _ in
            if image != nil { self?.backgroundColor = .clear }
        }
    }

    func loadBackdrop(path: String?) {
        backgroundColor = .systemGray4
        contentMode = .scaleAspectFill
        image = nil

        guard let path else { return }
        let url = URL(string: AppConstants.backdropBaseURL + path)
        sd_setImage(with: url, placeholderImage: nil) { [weak self] image, _, _, _ in
            if image != nil { self?.backgroundColor = .clear }
        }
    }

    func loadProfile(path: String?) {
        image = UIImage(systemName: "person.circle.fill")
        tintColor = .systemGray3
        contentMode = .scaleAspectFill

        guard let path else { return }
        let cleanPath = path.hasPrefix("/https") ? String(path.dropFirst()) : path
        guard let url = URL(string: AppConstants.profileBaseURL + cleanPath) else { return }
        sd_setImage(with: url, placeholderImage: nil) { [weak self] img, _, _, _ in
            if img != nil { self?.contentMode = .scaleAspectFill }
        }
    }
}
