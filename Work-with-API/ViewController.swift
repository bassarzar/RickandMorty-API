import UIKit
import SDWebImage
import SwiftyJSON

class ViewController: UIViewController, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {

    var character: Character!
    private let episodeQueue = DispatchQueue(label: "episodes.queue", attributes: .concurrent)
    var episodes: [Episode] = []

    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var statusLabel: UILabel!
    @IBOutlet weak var speciesLabel: UILabel!
    @IBOutlet weak var originLabel: UILabel!
    @IBOutlet weak var locationLabel: UILabel!
    @IBOutlet weak var quoteLabel: UILabel!
    @IBOutlet weak var collectionView: UICollectionView!

    override func viewDidLoad() {
        super.viewDidLoad()

        guard character != nil else {
            print("ERROR: character not set before presenting ViewController")
            return
        }

        setupUI()
        fetchEpisodes()
        showRandomQuote()

        collectionView.delegate = self
        collectionView.dataSource = self
    }

    func setupUI() {
        nameLabel.text = character.name
        statusLabel.text = character.status
        speciesLabel.text = character.species
        originLabel.text = "Origin: \(character.origin)"
        locationLabel.text = "Location: \(character.location)"

        if let url = URL(string: character.image) {
            imageView.sd_setImage(with: url)
        }

        switch character.status.lowercased() {
        case "alive": statusLabel.textColor = .systemGreen
        case "dead":  statusLabel.textColor = .systemRed
        default:      statusLabel.textColor = .systemGray
        }

        imageView.alpha = 0
        UIView.animate(withDuration: 0.8) {
            self.imageView.alpha = 1
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        imageView.layer.cornerRadius = imageView.frame.width / 2
        imageView.layer.masksToBounds = true
        imageView.layer.borderWidth = 3
        imageView.layer.borderColor = UIColor.systemBlue.cgColor
    }

    func showRandomQuote() {
        let quotes = [
            "Wubba Lubba Dub Dub!",
            "I'm Pickle Rick!",
            "Riggity Riggity Wrecked!",
            "Existence is pain to a Meeseeks.",
            "Sometimes science is more art than science."
        ]
        quoteLabel.text = quotes.randomElement()
    }

    func fetchEpisodes() {
        guard !character.episodeURLs.isEmpty else {
            print("No episodes for character")
            return
        }

        let group = DispatchGroup()
        var tempEpisodes: [Episode] = []
        let serialQueue = DispatchQueue(label: "episodes.serial.queue")

        for urlString in character.episodeURLs {
            guard let url = URL(string: urlString) else { continue }

            group.enter()
            URLSession.shared.dataTask(with: url) { data, _, error in

                defer { group.leave() }

                if let error = error {
                    print("Episode fetch error:", error)
                    return
                }

                guard let data = data,
                      let json = try? JSON(data: data) else { return }

                let episode = Episode(json: json)

                serialQueue.sync {
                    tempEpisodes.append(episode)
                }

            }.resume()
        }

        group.notify(queue: .main) {
            self.episodes = tempEpisodes.sorted { $0.code < $1.code }
            self.collectionView.reloadData()
        }
    }


    func collectionView(_ collectionView: UICollectionView,
                        numberOfItemsInSection section: Int) -> Int {
        return episodes.count
    }

    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView
            .dequeueReusableCell(withReuseIdentifier: "EpisodeCell", for: indexPath) as! CollectionViewCell

        let ep = episodes[indexPath.item]
        cell.titleLabel.text = ep.name
        cell.codeLabel.text = ep.code

        return cell
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: 150, height: 70)
    }
}

