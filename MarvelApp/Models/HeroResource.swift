import Foundation

struct HeroResource {
    let name: String
    let uri: String
}

extension HeroResource: Decodable {
    
    enum CodingKeys: String, CodingKey {
        case name
        case uri = "resourceURI"
    }
}

extension HeroResource: Hashable {}
