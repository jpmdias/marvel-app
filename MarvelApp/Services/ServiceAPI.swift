import Foundation

typealias Parameters = [String: String]

enum APIError: Error {
    case badResponse
    case decodeError
    case error(NSError)
    case invalidURL
    case noData
}

protocol ServiceAPI {
    func get<T: Decodable>(path: String, params: Parameters, completion: @escaping (Result<T, APIError>) -> ())
}

final class ServiceAPIImpl: ServiceAPI {

    static let shared = ServiceAPIImpl()

    private let jsonDecode = JSONDecoder()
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

    func get<T: Decodable>(path: String, params: Parameters, completion: @escaping (Result<T, APIError>) -> ()) {
        guard let url = generateURL(with: params) else {
            return completion(.failure(.invalidURL))
        }
        executeDataTaskAndDecode(with: url, completion: completion)
    }

    private func generateURL(with query: Parameters) -> URL? {
        let queryItems: [URLQueryItem] = query.map { URLQueryItem(name: $0.key, value: $0.value) }
        guard var urlComponents = URLComponents(string: baseURL) else {
            return nil
        }
        urlComponents.queryItems = queryItems
        return urlComponents.url
    }

    private func executeDataTaskAndDecode<T: Decodable>(with url: URL, completion: @escaping (Result<T, APIError>) -> ()) {
        session.dataTask(with: url) { (data, response, error) in
            if let error = error {
                return completion(.failure(.error(error as NSError)))
            }

            guard
                let httpResponse = response as? HTTPURLResponse,
                200...300 ~= httpResponse.statusCode
            else {
                return completion(.failure(.badResponse))
            }

            guard let data = data else {
                return completion(.failure(.noData))
            }

            do {
                let model = try self.jsonDecode.decode(T.self, from: data)
                completion(.success(model))
            } catch let error as NSError{
                print(error.localizedDescription)
                completion(.failure(.decodeError))
            }
        }.resume()
    }
}
