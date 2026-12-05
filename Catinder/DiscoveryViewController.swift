import UIKit

final class DiscoveryViewController: UIViewController {
    private let model: DiscoveryModel
    private let imageView = UIImageView()
    private let nameLabel = UILabel()
    private let spinner = UIActivityIndicatorView(style: .large)
    private let errorLabel = UILabel()
    private let nextButton = UIButton(type: .system)
    private let retryButton = UIButton(type: .system)

    init(model: DiscoveryModel) {
        self.model = model
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("Use init(model:)") }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Discovery"
        view.backgroundColor = .systemBackground

        imageView.contentMode = .scaleAspectFit
        imageView.preferredSymbolConfiguration = UIImage.SymbolConfiguration(pointSize: 88)
        imageView.tintColor = .systemIndigo
        imageView.isAccessibilityElement = true
        imageView.accessibilityIdentifier = "cat.image"
        nameLabel.font = .preferredFont(forTextStyle: .title1)
        nameLabel.adjustsFontForContentSizeCategory = true
        nameLabel.accessibilityIdentifier = "cat.name"

        spinner.isAccessibilityElement = true
        spinner.accessibilityLabel = "Loading cat"
        spinner.accessibilityIdentifier = "cat.loading"
        errorLabel.text = "Couldn’t load a cat."
        errorLabel.accessibilityIdentifier = "cat.error"
        errorLabel.font = .preferredFont(forTextStyle: .body)
        errorLabel.adjustsFontForContentSizeCategory = true
        errorLabel.numberOfLines = 0
        errorLabel.textAlignment = .center

        nextButton.configuration = .filled()
        nextButton.configuration?.title = "Next cat"
        nextButton.accessibilityIdentifier = "cat.next"
        retryButton.configuration = .filled()
        retryButton.configuration?.title = "Retry"
        retryButton.accessibilityIdentifier = "cat.retry"
        for button in [nextButton, retryButton] {
            button.addTarget(self, action: #selector(requestCat), for: .touchUpInside)
        }

        let stack = UIStackView(arrangedSubviews: [spinner, imageView, nameLabel, errorLabel, nextButton, retryButton])
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: view.layoutMarginsGuide.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: view.layoutMarginsGuide.trailingAnchor),
            stack.centerYAnchor.constraint(equalTo: view.safeAreaLayoutGuide.centerYAnchor)
        ])

        model.onStateChange = { [weak self] state in self?.render(state) }
        render(model.state)
        requestCat()
    }

    @objc private func requestCat() {
        Task { await model.loadCat() }
    }

    private func render(_ state: DiscoveryModel.State) {
        if state == .loading {
            spinner.startAnimating()
        } else {
            spinner.stopAnimating()
        }
        errorLabel.isHidden = state != .failed
        retryButton.isHidden = state != .failed
        retryButton.isEnabled = state == .failed

        if case let .loaded(cat) = state {
            imageView.image = UIImage(systemName: cat.imageName)
            imageView.accessibilityLabel = cat.breedName
            nameLabel.text = cat.id.capitalized
            nameLabel.accessibilityValue = cat.id
            imageView.isHidden = false
            nameLabel.isHidden = false
            nextButton.isHidden = false
            nextButton.isEnabled = true
        } else {
            imageView.isHidden = true
            nameLabel.isHidden = true
            nextButton.isHidden = true
            nextButton.isEnabled = false
        }
    }
}
