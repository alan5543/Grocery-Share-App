//
//  EmojiPicker.swift
//  GroceryRm
//
//  Created by Alan Yang on 29/3/2025.
//

// Sources/Views/Shared/EmojiPicker.swift
import SwiftUI

struct EmojiPicker: View {
    @Binding var selectedEmoji: String
    let emojis: [String]  // Custom list of emojis passed by the caller
    @Environment(\.dismiss) var dismiss

    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 20) {
                    ForEach(emojis, id: \.self) { emoji in
                        Button(action: {
                            selectedEmoji = emoji
                            dismiss()
                        }) {
                            Text(emoji)
                                .font(.system(size: 30))
                                .frame(width: 50, height: 50)
                                .background(selectedEmoji == emoji ? Colors.blue.opacity(0.2) : Color.clear)
                                .clipShape(Circle())
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Select an Emoji")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(Colors.darkPink)
                }
            }
        }
    }
}

struct EmojiPicker_Previews: PreviewProvider {
    static var previews: some View {
        EmojiPicker(
            selectedEmoji: .constant("😊"),
            emojis: ["😊", "😂", "😍", "🤓", "😎"]
        )
    }
}
