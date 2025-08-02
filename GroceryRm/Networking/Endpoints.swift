//
//  Endpoints.swift
//  GroceryRm
//
//  Created by Alan Yang on 29/3/2025.
//

import Foundation

enum Endpoints {
    case login
    case signup
    case createGroup
    case joinGroup
    case myGroups
    
    var url: URL {
            let baseURL = URL(string: Constants.apiBaseURL)!
            switch self {
            case .login:
                return baseURL.appendingPathComponent("auth/token/")
            case .signup:
                return baseURL.appendingPathComponent("auth/signup/")
            case .createGroup:
                return baseURL.appendingPathComponent("groups/create/")
            case .joinGroup:
                return baseURL.appendingPathComponent("groups/join/")
            case .myGroups:
                return baseURL.appendingPathComponent("groups/my-groups/")
            }
        }

    var method: String {
        switch self {
        case .login, .signup, .createGroup, .joinGroup:
            return "POST"
        case .myGroups:
            return "GET"
        }
    }
}
