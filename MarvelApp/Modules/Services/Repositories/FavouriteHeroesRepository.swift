import Combine
import Foundation

protocol FavouriteHeroesRepository {
    var favourites: CurrentValueSubject<[String: Int], Never> { get }
    
    func  set(hero: (name: String, id: Int), asFavourite: Bool)
}

final class FavouriteHeroesRepositoryImpl: FavouriteHeroesRepository {
    
    var favourites: CurrentValueSubject<[String: Int], Never>
    
    private let keyName = "favourite.heroes"
    
    init() {
        if let favourites = UserDefaults.standard.dictionary(forKey: keyName) as? [String: Int] {
            self.favourites = .init(favourites)
        } else {
            self.favourites = .init([:])
            update()
        }
    }
    
    func set(hero: (name: String, id: Int), asFavourite: Bool) {
        if asFavourite {
            favourites.value[hero.name] = hero.id
        } else {
            favourites.value[hero.name] = nil
        }
        update()
    }
    
    private func update() {
        UserDefaults.standard.set(favourites.value, forKey: keyName)
    }
}
