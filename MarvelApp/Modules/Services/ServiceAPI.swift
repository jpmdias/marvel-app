import Foundation
import Combine
import CryptoKit

typealias Parameters = [String: String]

enum APIError: Error {
    case badResponse
    case decodeError
    case error(NSError)
    case invalidURL
    case noData
}

final class ServiceAPI {

    private let jsonDecoder: JSONDecoder
    private let session: URLSession
    private let baseURL: String
    private let keys: (public: String, private: String)

    init(session: URLSession) {
        guard
            let path = Bundle.main.path(forResource: "APIConfiguration", ofType: "plist"),
            let data = NSDictionary(contentsOfFile: path) as? [String : String],
            let baseURL = data["BASE_URL"],
            let publicKey = data["PUBLIC_KEY"],
            let privateKey = data["PRIVATE_KEY"]
            else {
                fatalError("Missing configuration file APIConfiguration.plist or content mismatch.")
        }
        self.session = session
        self.baseURL = baseURL
        self.keys = (publicKey, privateKey)
        self.jsonDecoder = JSONDecoder()
    }

    func get<T: Decodable>(path: String, params: Parameters = [:], completion: @escaping (Result<T, Error>) -> Void) {
        guard let url = self.generateURL(path, with: params) else {
            return executeInMainThread(completion, with: .failure(APIError.invalidURL))
        }
        #if DEBUG
        print("Request:", url)
        #endif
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
                let model = try self.jsonDecoder.decode(T.self, from: data)
                self.executeInMainThread(completion, with: .success(model))
            } catch let DecodingError.typeMismatch(type, context)  {
                #if DEBUG
                print("Type '\(type)' mismatch:", context.debugDescription)
                print("codingPath:", context.codingPath)
                #endif
                self.executeInMainThread(completion, with: .failure(APIError.decodeError))
            } catch let error as NSError{
                #if DEBUG
                print(error.localizedDescription)
                #endif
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
        var queryItems: [URLQueryItem] = query.map { URLQueryItem(name: $0.key, value: $0.value) }

        let timestamp = Date().timeIntervalSince1970.description
        queryItems.append(URLQueryItem(name: "ts", value: timestamp))
        queryItems.append(URLQueryItem(name: "apikey", value: keys.public))
        queryItems.append(URLQueryItem(name: "hash", value: generateHash(with: timestamp)))

        guard var urlComponents = URLComponents(string: baseURL + path) else {
            return nil
        }

        urlComponents.queryItems = queryItems
        return urlComponents.url
    }

}

extension ServiceAPI {

    func generateHash(with timestamp: String) -> String {
        let inputData = Data((timestamp + keys.private + keys.public).utf8)
        return Insecure.MD5.hash(data: inputData).compactMap { String(format: "%02x", $0) }.joined()
    }
}
