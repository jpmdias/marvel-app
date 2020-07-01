import Foundation

extension Decodable {
    
    static var stubbed: Self? {
        Bundle.main.url(forResource: String(describing: self).lowercased(), withExtension: "json")
            .map { try? Data(contentsOf: $0) }
            .map { try? JSONDecoder().decode(Self.self, from: $0!) } as? Self
    }
}
