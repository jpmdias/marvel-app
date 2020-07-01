struct CharactersResponse {
    let count: Int
    let results: [Hero]
}

extension CharactersResponse: Decodable {

    enum CodingKeys: String, CodingKey {
        case count
        case results
    }

    enum ResponseKeys: String, CodingKey {
        case data
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: ResponseKeys.self)
        let data = try container.nestedContainer(keyedBy: CodingKeys.self, forKey: .data)
        count = try data.decode(Int.self, forKey: .count)
        results = try data.decode([Hero].self, forKey: .results)
    }
}
