//
//  SummaryHeader.swift
//  GroceryRm
//
//  Created by Alan Yang on 30/3/2025.
//

import SwiftUI

struct SummaryHeader: View {
    let groupName: String
    let month: Int
    let year: Int
    
    var body: some View {
        VStack {
//            Text(groupName)
//                .font(.custom("AvenirNext-Bold", size: 32))
//                .foregroundColor(.white)
            Text("Summary - \(monthName(month)) \(year)")
                .font(.custom("AvenirNext-Medium", size: 16))
                .foregroundColor(.white.opacity(0.9))
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [Colors.pink, Colors.pink.opacity(0.8)]),
                startPoint: .leading,
                endPoint: .trailing
            )
        )
    }
    
    private func monthName(_ month: Int) -> String {
        let formatter = DateFormatter()
        return formatter.monthSymbols[month - 1]
    }
}

struct SummaryHeader_Previews: PreviewProvider {
    static var previews: some View {
        SummaryHeader(
            groupName: "Family Group",
            month: 3,
            year: 2025
        )
        .previewLayout(.sizeThatFits)
        .background(Color.gray.opacity(0.1))
        .previewDisplayName("Summary Header")
    }
}
