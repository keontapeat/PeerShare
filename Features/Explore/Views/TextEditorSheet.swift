import SwiftUI

struct TextEditorSheet: View {
    @Binding var text: String
    @Binding var selectedColor: Color
    @Binding var selectedFont: StoryEditor.TextFont
    let onComplete: (String) -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var currentText = ""
    @State private var showingColorPicker = false
    @State private var showingFontPicker = false
    
    private let textColors: [Color] = [
        .white, .black, .red, .blue, .green, .yellow, .purple, .orange, .pink, .cyan
    ]
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Text Input Area
                ZStack {
                    // Background with gradient
                    LinearGradient(
                        colors: [Color.black, Color.gray.opacity(0.8)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .ignoresSafeArea()
                    
                    // Text Input
                    VStack {
                        Spacer()
                        
                        TextField("Type your message...", text: $currentText, axis: .vertical)
                            .font(selectedFont.systemFont)
                            .foregroundColor(selectedColor)
                            .multilineTextAlignment(.center)
                            .lineLimit(5)
                            .padding(.horizontal, 40)
                            .background(Color.clear)
                        
                        Spacer()
                    }
                }
                .frame(height: 400)
                
                // Tools Section
                VStack(spacing: 24) {
                    // Color Picker
                    VStack(spacing: 12) {
                        HStack {
                            Text("Color")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.primary)
                            
                            Spacer()
                        }
                        .padding(.horizontal, 20)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 16) {
                                ForEach(textColors, id: \.self) { color in
                                    Circle()
                                        .fill(color)
                                        .frame(width: 40, height: 40)
                                        .overlay(
                                            Circle()
                                                .stroke(selectedColor == color ? Color.blue : Color.gray.opacity(0.3), lineWidth: 2)
                                        )
                                        .onTapGesture {
                                            selectedColor = color
                                            let impactFeedback = UIImpactFeedbackGenerator(style: .light)
                                            impactFeedback.impactOccurred()
                                        }
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                    }
                    
                    // Font Picker
                    VStack(spacing: 12) {
                        HStack {
                            Text("Font")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.primary)
                            
                            Spacer()
                        }
                        .padding(.horizontal, 20)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 16) {
                                ForEach(StoryEditor.TextFont.allCases, id: \.self) { font in
                                    VStack(spacing: 8) {
                                        Text("Aa")
                                            .font(font.systemFont)
                                            .foregroundColor(.primary)
                                        
                                        Text(font.rawValue)
                                            .font(.system(size: 12, weight: .medium))
                                            .foregroundColor(.secondary)
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 12)
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(selectedFont == font ? Color.blue.opacity(0.2) : Color.gray.opacity(0.1))
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(selectedFont == font ? Color.blue : Color.clear, lineWidth: 2)
                                    )
                                    .onTapGesture {
                                        selectedFont = font
                                        let impactFeedback = UIImpactFeedbackGenerator(style: .light)
                                        impactFeedback.impactOccurred()
                                    }
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                    }
                    
                    // Action Buttons
                    HStack(spacing: 16) {
                        Button(action: {
                            dismiss()
                        }) {
                            Text("Cancel")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.red)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(Color.red.opacity(0.1))
                                .cornerRadius(12)
                        }
                        
                        Button(action: {
                            onComplete(currentText)
                            dismiss()
                        }) {
                            Text("Add Text")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(currentText.isEmpty ? Color.gray : Color.blue)
                                .cornerRadius(12)
                        }
                        .disabled(currentText.isEmpty)
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.vertical, 24)
                .background(Color(.systemBackground))
            }
            .navigationTitle("Add Text")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarHidden(true)
        }
        .onAppear {
            currentText = text
        }
    }
}

#if DEBUG
struct TextEditorSheet_Previews: PreviewProvider {
    static var previews: some View {
        TextEditorSheet(
            text: .constant(""),
            selectedColor: .constant(.white),
            selectedFont: .constant(.modern)
        ) { _ in }
    }
}
#endif