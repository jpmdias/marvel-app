import Foundation

struct HeroResource {
    let name: String
    let resourceURI: String
}

extension HeroResource: Decodable {}
