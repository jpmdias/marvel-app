import Foundation

struct Hero {
    let id: Int
    let name: String
    let comics: [HeroResource]
    let events: [HeroResource]
    let stories: [HeroResource]
    let series: [HeroResource]
}

extension Hero: Decodable {

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case comics
        case events
        case stories
        case series
    }

    enum CollectionKeys: String, CodingKey {
        case items
    }

    init(from decoder: Decoder) throws {
        let json = try decoder.container(keyedBy: CodingKeys.self)
        id = try json.decode(Int.self, forKey: .id)
        name = try json.decode(String.self, forKey: .name)

        let comics = try json.nestedContainer(keyedBy: CollectionKeys.self, forKey: .comics)
        self.comics = try comics.decode([HeroResource].self, forKey: .items)

        let events = try json.nestedContainer(keyedBy: CollectionKeys.self, forKey: .events)
        self.events = try events.decode([HeroResource].self, forKey: .items)

        let stories = try json.nestedContainer(keyedBy: CollectionKeys.self, forKey: .stories)
        self.stories = try stories.decode([HeroResource].self, forKey: .items)

        let series = try json.nestedContainer(keyedBy: CollectionKeys.self, forKey: .series)
        self.series = try series.decode([HeroResource].self, forKey: .items)
    }

}

extension Hero: Hashable {
    
    static func == (lhs: Hero, rhs: Hero) -> Bool {
        lhs.id == rhs.id
    }
}

extension Hero: Identifiable {}
