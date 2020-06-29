import Foundation

typealias Parameters = [String: Any]

enum Method: String {
    case get = "GET"
}

final class ServiceAPI {

    enum APIError: Error {
        case badHTTPResponse
        case decodeError
        case invalidURL
        case invalidResponse
        case noData
    }

    static let shared = ServiceAPI()

    private let session = URLSession.shared
    private let baseURL: String

    private init() {
        guard
            let path = Bundle.main.path(forResource: "APIConfiguration", ofType: "plist"),
            let data = NSDictionary(contentsOfFile: path) as? [String : String],
            let baseURL = data["BASE_URL"]
        else {
            fatalError("Missing configuration file APIConfiguration.plist or content mismatch.")
        }
        self.baseURL = baseURL
    }
}
