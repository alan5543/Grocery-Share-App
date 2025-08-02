//
//  SplitPreference.swift
//  GroceryRm
//
//  Created by Alan Yang on 6/4/2025.
//

import SwiftUI

enum SplitPreference: String, CaseIterable, Identifiable {
    case selectIndividually = "Split Below"
    case defaultEvenly = "All Evenly"
    case defaultByUser = "All By User"

    var id: String { self.rawValue }
}
