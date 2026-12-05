import UIKit

final class FavoritesViewController: UITableViewController {
    private let favorites: FavoritesStore
    private let emptyLabel = UILabel()

    init(favorites: FavoritesStore) {
        self.favorites = favorites
        super.init(style: .plain)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("Use init(favorites:)") }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Favorites"
        tableView.allowsSelection = false
        tableView.register(FavoriteCell.self, forCellReuseIdentifier: FavoriteCell.reuseIdentifier)

        emptyLabel.text = "No favorites yet"
        emptyLabel.accessibilityIdentifier = "favorites.empty"
        emptyLabel.textAlignment = .center
        emptyLabel.textColor = .secondaryLabel
        emptyLabel.font = .preferredFont(forTextStyle: .body)
        emptyLabel.adjustsFontForContentSizeCategory = true
        emptyLabel.sizeToFit()
        emptyLabel.frame.size.height += 32
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refreshFavorites()
    }

    private func refreshFavorites() {
        tableView.tableHeaderView = favorites.cats.isEmpty ? emptyLabel : nil
        tableView.reloadData()
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        favorites.cats.count
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: FavoriteCell.reuseIdentifier, for: indexPath) as! FavoriteCell
        let cat = favorites.cats[indexPath.row]
        cell.configure(with: cat) { [weak self] in
            self?.favorites.remove(id: cat.id)
            self?.refreshFavorites()
        }
        return cell
    }
}

private final class FavoriteCell: UITableViewCell {
    static let reuseIdentifier = "FavoriteCell"

    private let nameLabel = UILabel()
    private let removeButton = UIButton(type: .system)
    private var onRemove: (() -> Void)?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        isAccessibilityElement = false
        nameLabel.font = .preferredFont(forTextStyle: .headline)
        nameLabel.adjustsFontForContentSizeCategory = true
        nameLabel.numberOfLines = 0

        removeButton.configuration = .tinted()
        removeButton.configuration?.title = "Remove"
        removeButton.setContentCompressionResistancePriority(.required, for: .horizontal)
        removeButton.addTarget(self, action: #selector(removeTapped), for: .touchUpInside)

        let row = UIStackView(arrangedSubviews: [nameLabel, removeButton])
        row.alignment = .center
        row.spacing = 12
        row.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(row)
        let margins = contentView.layoutMarginsGuide
        NSLayoutConstraint.activate([
            row.leadingAnchor.constraint(equalTo: margins.leadingAnchor),
            row.trailingAnchor.constraint(equalTo: margins.trailingAnchor),
            row.topAnchor.constraint(equalTo: margins.topAnchor),
            row.bottomAnchor.constraint(equalTo: margins.bottomAnchor)
        ])
        removeButton.setContentHuggingPriority(.required, for: .horizontal)
        accessibilityElements = [nameLabel, removeButton]
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("Use init(style:reuseIdentifier:)") }

    func configure(with cat: Cat, onRemove: @escaping () -> Void) {
        self.onRemove = onRemove
        nameLabel.text = cat.id.capitalized
        nameLabel.accessibilityIdentifier = "favorite.\(cat.id)"
        nameLabel.accessibilityValue = cat.id
        removeButton.accessibilityIdentifier = "favorite.remove.\(cat.id)"
        removeButton.accessibilityLabel = "Remove \(cat.id.capitalized)"
    }

    @objc private func removeTapped() {
        onRemove?()
    }
}
