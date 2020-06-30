import Foundation
import Combine

typealias Parameters = [String: String]

enum APIError: Error {
    case badResponse
    case decodeError
    case error(NSError)
    case invalidURL
    case noData
}

final class ServiceAPI {

    static let shared = ServiceAPI()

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

    func get<T: Decodable>(path: String, params: Parameters = [:], completion: @escaping (Result<T, Error>) -> Void) {
            guard let url = self.generateURL(path, with: params) else {
                return executeInMainThread(completion, with: .failure(APIError.invalidURL))
            }
            self.session.dataTask(with: url) { [weak self] (data, response, error) in
                guard let self = self else { return }

                if let error = error {
                    return self.executeInMainThread(completion, with: .failure(APIError.error(error as NSError)))
                }

                guard
                    let httpResponse = response as? HTTPURLResponse,
                    200...300 ~= httpResponse.statusCode
                else {
                    return self.executeInMainThread(completion, with: .failure(APIError.badResponse))
                }

                guard let data = data else {
                    return self.executeInMainThread(completion, with: .failure(APIError.noData))
                }

                do {
                    let model = try self.jsonDecode.decode(T.self, from: data)
                    self.executeInMainThread(completion, with: .success(model))
                } catch let error as NSError{
                    print(error.localizedDescription)
                    self.executeInMainThread(completion, with: .failure(APIError.decodeError))
                }
            }.resume()
    }

    private func executeInMainThread<T: Decodable>(_ completion: @escaping (Result<T, Error>) -> Void, with result: Result<T, Error>) {
        DispatchQueue.main.async {
            completion(result)
        }
    }

    private func generateURL(_ path: String, with query: Parameters) -> URL? {
        let queryItems: [URLQueryItem] = query.map { URLQueryItem(name: $0.key, value: $0.value) }
        guard var urlComponents = URLComponents(string: baseURL + path) else {
            return nil
        }
        urlComponents.queryItems = queryItems
        return urlComponents.url
    }
}
