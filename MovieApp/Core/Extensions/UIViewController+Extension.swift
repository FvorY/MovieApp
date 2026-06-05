import UIKit

extension UIViewController {
    func showAlert(title: String = "Error", message: String, retryAction: (() -> Void)? = nil) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Dismiss", style: .cancel))
        if let retry = retryAction {
            alert.addAction(UIAlertAction(title: "Retry", style: .default) { _ in retry() })
        }
        present(alert, animated: true)
    }
}
