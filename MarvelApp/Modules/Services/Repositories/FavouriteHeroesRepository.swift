import Combine
import Foundation

protocol FavouriteHeroesRepository {
    var favourites: CurrentValueSubject<Set<Int>, Never> { get }

    func  set(heroID: Int, asFavourite: Bool)
}

final class FavouriteHeroesRepositoryImpl: FavouriteHeroesRepository {

    var favourites: CurrentValueSubject<Set<Int>, Never>

    private let keyName = "favourite.heroes"

    init() {
        if let favourites = UserDefaults.standard.array(forKey: keyName) as? [Int] {
            print("Favourites:", favourites)
            self.favourites = .init(Set(favourites))
        } else {
            self.favourites = .init([])
            update()
        }
    }

    func set(heroID: Int, asFavourite: Bool) {
        if asFavourite {
            print("Inserted")
            favourites.value.insert(heroID)
        } else {
            print("Removed")
            favourites.value.remove(heroID)
        }
        update()
    }

    private func update() {
        UserDefaults.standard.set(Array(favourites.value), forKey: keyName)
    }
}
