//
//  Models.swift
//  NetworkingStarter
//
//  Created by Roy Dimapilis on 9/17/25.
//

import Foundation

public struct Post: Codable, Identifiable, Hashable {
    public var userId: Int
    public var id: Int
    public var title: String
    public var body: String
}
