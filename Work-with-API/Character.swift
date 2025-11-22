import Foundation
import SwiftyJSON

struct Character {
    var name: String = ""
    var status: String = ""
    var species: String = ""
    var image: String = ""
    var origin: String = ""
    var location: String = ""
    var episodeURLs: [String] = []
    
    init() { }
    
    init(json: JSON) {
        name = json["name"].stringValue
        status = json["status"].stringValue
        species = json["species"].stringValue
        image = json["image"].stringValue
        origin = json["origin"]["name"].stringValue
        location = json["location"]["name"].stringValue
        episodeURLs = json["episode"].arrayValue.map { $0.stringValue }
    }
}


struct Episode {
    var name: String = ""
    var code: String = ""
    var airDate: String = ""
    
    init() { }
    
    init(json: JSON) {
        name = json["name"].stringValue
        code = json["episode"].stringValue
        airDate = json["air_date"].stringValue
    }
}


struct CharacterResponse {
    var results: [Character] = []

    init(json: JSON) {
        results = json["results"].arrayValue.map { Character(json: $0) }
        
    }
}
