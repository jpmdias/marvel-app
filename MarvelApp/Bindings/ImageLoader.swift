import SwiftUI
import UIKit

private let _cache = NSCache<AnyObject, AnyObject>()

final class ImageLoader: ObservableObject {

    @Published var image: UIImage?
    @Published var isLoading = false

    var imageCache = _cache

    func load(with imageURL: URL) {
        let imageKey = imageURL.absoluteURL as AnyObject
        if let cachedImage = imageCache.object(forKey: imageKey) as? UIImage {
            self.image = cachedImage
            return
        }
        DispatchQueue.global(qos: .background).async { [weak self] in
            guard
                let data = try? Data(contentsOf: imageURL),
                let image = UIImage(data: data)
            else { return }
            self?.imageCache.setObject(image, forKey: imageKey)
            DispatchQueue.main.async {
                self?.image = image
            }
        }
    }
}
