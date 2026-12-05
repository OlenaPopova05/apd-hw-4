import UIKit

final class DiscoveryViewController: UIViewController {
    private let model: DiscoveryModel
    private let favorites: FavoritesStore
    private let imageView = UIImageView()
    private let nameLabel = UILabel()
    private let spinner = UIActivityIndicatorView(style: .large)
    private let errorLabel = UILabel()
    private let nextButton = UIButton(type: .system)
    private let favoriteButton = UIButton(type: .system)
    private let retryButton = UIButton(type: .system)
    private let breedLabel = UILabel()
    private var breedButtons: [BreedFilter: UIButton] = [:]

    init(model: DiscoveryModel, favorites: FavoritesStore) {
        self.model = model
        self.favorites = favorites
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("Use init(model:favorites:)") }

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
        favoriteButton.configuration = .tinted()
        favoriteButton.accessibilityIdentifier = "cat.favorite"
        favoriteButton.addTarget(self, action: #selector(saveFavorite), for: .touchUpInside)
        retryButton.configuration = .filled()
        retryButton.configuration?.title = "Retry"
        retryButton.accessibilityIdentifier = "cat.retry"
        for button in [nextButton, retryButton] {
            button.addTarget(self, action: #selector(requestCat), for: .touchUpInside)
        }

        let stack = UIStackView(arrangedSubviews: [
            makeBreedPicker(), spinner, imageView, nameLabel, errorLabel, nextButton, favoriteButton, retryButton
        ])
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

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        render(model.state)
    }

    @objc private func saveFavorite() {
        guard case let .loaded(cat) = model.state else { return }
        favorites.add(cat)
        render(model.state)
    }

    @objc private func requestCat() {
        Task { await model.loadCat() }
    }

    private func makeBreedPicker() -> UIStackView {
        breedLabel.text = "Breed"
        breedLabel.font = .preferredFont(forTextStyle: .subheadline)
        breedLabel.accessibilityIdentifier = "breed.selection"
        let picker = UIStackView(arrangedSubviews: [breedLabel])
        picker.spacing = 6
        picker.alignment = .center
        for breed in BreedFilter.allCases {
            let button = UIButton(type: .system)
            button.accessibilityIdentifier = "breed.\(breed.rawValue)"
            button.addAction(UIAction { [weak self] _ in
                Task { await self?.model.loadCat(selecting: breed) }
            }, for: .touchUpInside)
            picker.addArrangedSubview(button)
            breedButtons[breed] = button
        }
        return picker
    }

    private func render(_ state: DiscoveryModel.State) {
        breedLabel.accessibilityValue = model.selectedBreed.rawValue
        for (breed, button) in breedButtons {
            button.isSelected = breed == model.selectedBreed
            var configuration: UIButton.Configuration = button.isSelected ? .filled() : .tinted()
            configuration.title = breed.rawValue.capitalized
            button.configuration = configuration
            button.isEnabled = state != .loading
        }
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
            favoriteButton.configuration?.title = favorites.contains(id: cat.id) ? "Saved to favorites" : "Add to favorites"
            favoriteButton.isHidden = false
            favoriteButton.isEnabled = true
        } else {
            imageView.isHidden = true
            nameLabel.isHidden = true
            nextButton.isHidden = true
            nextButton.isEnabled = false
            favoriteButton.isHidden = true
            favoriteButton.isEnabled = false
        }
    }
}
