import UIKit
import SDWebImage

class TableViewCell: UITableViewCell {

    @IBOutlet weak var imageImageView: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var statusLabel: UILabel!
    @IBOutlet weak var speciesLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
    
    func setData(character: Character) {
        nameLabel.text = character.name
        statusLabel.text = character.status
        speciesLabel.text = character.species
        imageImageView.sd_setImage(with: URL(string: character.image))
        
    }
}
