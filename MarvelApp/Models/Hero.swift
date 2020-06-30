import Foundation

struct Hero {
    let id: Int
    let name: String
    let comics: [HeroResource]
    let events: [HeroResource]
    let stories: [HeroResource]
    let series: [HeroResource]
}

extension Hero: Decodable {}

extension Hero: Hashable {
    
    static func == (lhs: Hero, rhs: Hero) -> Bool {
        lhs.id == rhs.id
    }
}

extension Hero: Identifiable {}
