//
//  AddReceiptViewModel.swift
//  GroceryRm
//
//  Created by Alan Yang on 31/3/2025.
//

import Foundation
import UIKit

class AddReceiptViewModel: ObservableObject {
    @Published var groupMembers: [GroupMember] = []
    @Published var receiptPreview: ReceiptPreviewResponse?
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false
    @Published var categories: [PurchaseCategory] = []

    private let groupId: String

    init(groupId: String) {
        self.groupId = groupId
    }
    
    
    func fetchCategories(groupId: String) async {
        do {
            let url = URL(string: Constants.apiBaseURL + "categories/\(groupId)/")!
//            let url = URL(string: "http://127.0.0.1:8000/api/categories/\(groupId)/")!
            let response: [PurchaseCategory] = try await APIClient.shared.request(url, method: "GET")
            await MainActor.run {
                self.categories = response
                self.errorMessage = nil
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
            }
        }
    }

    func fetchGroupMembers() async {
        do {
            let url = URL(string: Constants.apiBaseURL + "groups/\(groupId)/members/")!
//            let url = URL(
//                string: "http://127.0.0.1:8000/api/groups/\(groupId)/members/")!
            let response: [GroupMember] = try await APIClient.shared.request(
                url, method: "GET")
            await MainActor.run {
                self.groupMembers = response
                self.errorMessage = nil
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
            }
        }
    }

    func uploadImage(_ image: UIImage) async {
        await MainActor.run {
            self.isLoading = true
        }

        do {
            print("uploadImage")
            
            let url = URL(string: Constants.apiBaseURL + "groups/\(groupId)/receipts/preview/")!

//            let url = URL(
//                string:
//                    "http://127.0.0.1:8000/api/groups/\(groupId)/receipts/preview/"
//            )!
            guard let imageData = image.jpegData(compressionQuality: 0.8) else {
                throw URLError(.badURL)
            }
            
            print("imageData", imageData)

            // Create multipart form-data
            let boundary = "Boundary-\(UUID().uuidString)"
            var body = Data()
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append(
                "Content-Disposition: form-data; name=\"image\"; filename=\"receipt.jpg\"\r\n"
                    .data(using: .utf8)!)
            body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
            body.append(imageData)
            body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)

            print("ReceiptPreviewResponse Start")
            
            let response: ReceiptPreviewResponse = try await APIClient.shared
                .requestWithMultipart(
                    url,
                    method: "POST",
                    boundary: boundary,
                    body: body
                )
            
            print("ReceiptPreviewResponse", response)
            
            await MainActor.run {
                self.receiptPreview = response
                self.isLoading = false
                self.errorMessage = nil
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
        }
    }

    func confirmReceipt(_ request: ReceiptConfirmationRequest) async -> Bool {
        do {
            let url = URL(string: Constants.apiBaseURL + "groups/\(groupId)/receipts/confirm/")!

//            let url = URL(
//                string:
//                    "http://127.0.0.1:8000/api/groups/\(groupId)/receipts/confirm/"
//            )!

            // Use JSONEncoder instead of JSONSerialization
            let jsonData = try JSONEncoder().encode(request)

            let _: ReceiptConfirmationResponse = try await APIClient.shared
                .request(url, method: "POST", body: jsonData)
            await MainActor.run {
                self.errorMessage = nil
            }
            return true
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
            }
            return false
        }
    }
}
