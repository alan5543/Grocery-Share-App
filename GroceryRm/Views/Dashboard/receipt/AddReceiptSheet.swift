//
//  AddReceiptSheet.swift
//  GroceryRm
//
//  Created by Alan Yang on 31/3/2025.
//

import PhotosUI
import SwiftUI
import UIKit

struct AddReceiptSheet: View {
    @StateObject private var viewModel: AddReceiptViewModel
    @Environment(\.dismiss) var dismiss

    @State private var showingImagePicker = false
    @State private var showingCamera = false
    @State private var showingConfirmationForm = false
    @State private var selectedImage: UIImage?

    let groupId: String

    init(groupId: String) {
        self.groupId = groupId
        self._viewModel = StateObject(
            wrappedValue: AddReceiptViewModel(groupId: groupId))
    }

    var body: some View {
        ZStack {
            VStack(spacing: 20) {
                Text("Add Receipt")
                    .font(.custom("AvenirNext-DemiBold", size: 22))
                    .padding(.top, 20)
                    .foregroundColor(Color(uiColor: .darkGray))

                // Camera Button
                ActionButton(
                    icon: "camera.fill",
                    label: "Take a Photo",
                    color: Color(red: 0.1, green: 0.5, blue: 0.9),  // Nice blue
                    action: { showingCamera = true }
                )
                .disabled(viewModel.isLoading)

                // Album Button
                ActionButton(
                    icon: "photo.stack.fill",
                    label: "Select from Album",
                    color: Color(red: 0.3, green: 0.7, blue: 0.4),  // Greenish
                    action: { showingImagePicker = true }
                )
                .disabled(viewModel.isLoading)

                // Manual Form Button
                ActionButton(
                    icon: "text.book.closed.fill",
                    label: "Manual Form",
                    color: Color(red: 0.8, green: 0.4, blue: 0.6),  // Pinkish
                    action: {
                        viewModel.receiptPreview = nil  // Clear any previous preview for manual input
                        showingConfirmationForm = true
                    }
                )
                .disabled(viewModel.isLoading)

                Spacer()
            }
            .padding(.horizontal, 24)
            .blur(radius: viewModel.isLoading ? 3 : 0)

            // Loading Indicator Overlay
            if viewModel.isLoading {
                Color.black.opacity(0.3)  // Dimmed background
                    .ignoresSafeArea()
                VStack {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle())
                        .scaleEffect(1.5)
                        .padding()
                    Text("Uploading Image...")
                        .font(.custom("AvenirNext-Medium", size: 16))
                        .foregroundColor(.white)
                }
                .padding()
                .background(Color.gray.opacity(0.8))
                .cornerRadius(10)
                .shadow(radius: 10)
            }
        }
        .sheet(isPresented: $showingImagePicker) {
            PhotoPicker(image: $selectedImage)
        }
        .sheet(isPresented: $showingCamera) {
            CameraPicker(image: $selectedImage)
        }
        .sheet(isPresented: $showingConfirmationForm) {
            ConfirmationFormView(
                groupId: groupId,
                viewModel: viewModel,
                receiptPreview: viewModel.receiptPreview,
                onDismiss: {
                    showingConfirmationForm = false
                    dismiss()
                }
            )
        }
        .task {
            await viewModel.fetchGroupMembers()
        }
        .onChange(of: selectedImage) {
            if let image = selectedImage {
                Task {
                    await viewModel.uploadImage(image)
                    showingConfirmationForm = true
                }
            }
        }
    }
}

// Photo Picker (for selecting from album)
struct PhotoPicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?

    func makeUIViewController(context: Context) -> PHPickerViewController {
        var config = PHPickerConfiguration()
        config.filter = .images
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(
        _ uiViewController: PHPickerViewController, context: Context
    ) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let parent: PhotoPicker

        init(_ parent: PhotoPicker) {
            self.parent = parent
        }

        func picker(
            _ picker: PHPickerViewController,
            didFinishPicking results: [PHPickerResult]
        ) {
            picker.dismiss(animated: true)
            guard let provider = results.first?.itemProvider else { return }
            if provider.canLoadObject(ofClass: UIImage.self) {
                provider.loadObject(ofClass: UIImage.self) { image, _ in
                    DispatchQueue.main.async {
                        self.parent.image = image as? UIImage
                    }
                }
            }
        }
    }
}

struct ActionButton: View {
    let icon: String
    let label: String
    let color: Color
    let action: () -> Void

    @State private var isPressed = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .bold))
                Text(label)
                    .font(.custom("AvenirNext-Medium", size: 17))
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(color.opacity(isPressed ? 0.7 : 1.0))
            .foregroundColor(.white)
            .cornerRadius(12)
            .shadow(color: color.opacity(0.3), radius: 10, x: 0, y: 5)
            .scaleEffect(isPressed ? 0.96 : 1.0)
            .animation(.easeInOut(duration: 0.2), value: isPressed)
        }
        .buttonStyle(PlainButtonStyle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in isPressed = true }
                .onEnded { _ in isPressed = false }
        )
    }
}

// Camera Picker (for taking a photo)
struct CameraPicker: UIViewControllerRepresentable {
    @Binding var image: UIImage?

    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(
        _ uiViewController: UIImagePickerController, context: Context
    ) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    class Coordinator: NSObject, UIImagePickerControllerDelegate,
        UINavigationControllerDelegate
    {
        let parent: CameraPicker

        init(_ parent: CameraPicker) {
            self.parent = parent
        }

        func imagePickerController(
            _ picker: UIImagePickerController,
            didFinishPickingMediaWithInfo info: [UIImagePickerController
                .InfoKey: Any]
        ) {
            picker.dismiss(animated: true)
            if let image = info[.originalImage] as? UIImage {
                DispatchQueue.main.async {
                    self.parent.image = image
                }
            }
        }

        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            picker.dismiss(animated: true)
        }
    }
}
