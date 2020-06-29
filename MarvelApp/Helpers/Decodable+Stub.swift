//
//  Decodable+Stub.swift
//  MarvelApp
//
//  Created by user176343 on 6/29/20.
//  Copyright © 2020 jpmdias. All rights reserved.
//

import Foundation

extension Decodable {

    static var stubbed: Self? {
        Bundle.main.url(forResource: String(describing: self).lowercased(), withExtension: "json")
            .map { try? Data(contentsOf: $0) }
            .map { try? JSONDecoder().decode(Self.self, from: $0!) } as? Self
    }
}
