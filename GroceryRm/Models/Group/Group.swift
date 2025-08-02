//
//  Group.swift
//  GroceryRm
//
//  Created by Alan Yang on 29/3/2025.
//

import Foundation

struct Group: Codable, Identifiable {
    let id: UUID
    let name: String
    let icon: String
    let creator: Int
    let inviteCode: String
    let createdAt: String

    var creationDate: Date? {
        ISO8601DateFormatter().date(from: createdAt)
    }

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case icon
        case creator
        case inviteCode = "invite_code"
        case createdAt = "created_at"
    }
}
