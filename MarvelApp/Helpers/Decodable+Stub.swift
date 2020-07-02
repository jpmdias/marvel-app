import Foundation

extension Decodable {
    
    static func stub(resourceName: String) -> Self {
        Bundle.main.url(forResource: resourceName, withExtension: "json")
            .map { try! Data(contentsOf: $0) }
            .map { try! JSONDecoder().decode(Self.self, from: $0) }!
    }
}
