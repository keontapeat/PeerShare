import SwiftUI

struct SafeCreateStoryView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var themeManager: ThemeManager
    @State private var showingPhotoLibrary = false
    @State private var showingCamera = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background
                LinearGradient(
                    colors: [Color.blue.opacity(0.1), Color.purple.opacity(0.1)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 30) {
                    // Icon
                    ZStack {
                        Circle()
                            .fill(Color.blue.opacity(0.2))
                            .frame(width: 100, height: 100)
                        
                        Image(systemName: "camera.fill")
                            .font(.system(size: 40, weight: .medium))
                            .foregroundColor(.blue)
                    }
                    
                    // Title
                    VStack(spacing: 8) {
                        Text("Create Story")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(themeManager.text)
                        
                        Text("Share your moment with friends")
                            .font(.system(size: 16))
                            .foregroundColor(themeManager.secondaryText)
                            .multilineTextAlignment(.center)
                    }
                    
                    // Action Buttons
                    VStack(spacing: 16) {
                        Button(action: {
                            showingCamera = true
                        }) {
                            HStack(spacing: 12) {
                                Image(systemName: "camera.fill")
                                    .font(.system(size: 18, weight: .medium))
                                Text("Take Photo")
                                    .font(.system(size: 18, weight: .semibold))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                LinearGradient(
                                    colors: [Color.blue, Color.blue.opacity(0.8)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(25)
                        }
                        
                        Button(action: {
                            showingPhotoLibrary = true
                        }) {
                            HStack(spacing: 12) {
                                Image(systemName: "photo.on.rectangle")
                                    .font(.system(size: 18, weight: .medium))
                                Text("Choose from Gallery")
                                    .font(.system(size: 18, weight: .semibold))
                            }
                            .foregroundColor(themeManager.primary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(themeManager.primary.opacity(0.1))
                            .cornerRadius(25)
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    Spacer()
                }
                .padding(.top, 50)
            }
            .navigationTitle("Create Story")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(themeManager.primary)
                }
            }
        }
        .sheet(isPresented: $showingPhotoLibrary) {
            PhotoLibraryPicker { selectedImage in
                if let image = selectedImage {
                    // Handle selected image
                    handleImageSelection(image)
                }
            }
        }
        .sheet(isPresented: $showingCamera) {
            SimpleCameraView()
        }
    }
    
    private func handleImageSelection(_ image: UIImage) {
        // Handle the selected image for story creation
        dismiss()
    }
}

// MARK: - Simple Camera View
struct SimpleCameraView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var themeManager: ThemeManager
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                Image(systemName: "camera.viewfinder")
                    .font(.system(size: 80))
                    .foregroundColor(themeManager.primary)
                
                Text("Camera Feature")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(themeManager.text)
                
                Text("Camera functionality will be available soon")
                    .font(.system(size: 16))
                    .foregroundColor(themeManager.secondaryText)
                    .multilineTextAlignment(.center)
                
                Button(action: {
                    dismiss()
                }) {
                    Text("Close")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(themeManager.primary)
                        .cornerRadius(25)
                }
                .padding(.horizontal, 40)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(themeManager.background)
            .navigationTitle("Camera")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(themeManager.primary)
                }
            }
        }
    }
}

#if DEBUG
struct SafeCreateStoryView_Previews: PreviewProvider {
    static var previews: some View {
        SafeCreateStoryView()
            .environmentObject(ThemeManager.shared)
    }
}
#endif