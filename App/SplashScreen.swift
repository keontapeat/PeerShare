import SwiftUI

struct SplashScreen: View {
    @EnvironmentObject private var themeManager: ThemeManager
    @State private var isAnimating = false
    @State private var logoScale: CGFloat = 0.1
    @State private var logoRotation: Double = 0
    @State private var logoOpacity: Double = 0
    @State private var blurRadius: CGFloat = 50
    @State private var textOpacity: Double = 0
    @State private var particleOpacity: Double = 0
    @State private var waveOffset: CGFloat = 0
    @State private var pulseScale: CGFloat = 0.8
    @State private var showingParticles = false
    @State private var brandingOffset: CGFloat = 100
    @State private var gradientPhase: Double = 0
    @State private var ringExpansion: CGFloat = 0
    @State private var progressValue: CGFloat = 0
    @State private var glowIntensity: CGFloat = 0
    @State private var cameraShutter: Bool = false
    
    var body: some View {
        ZStack {
            // Premium Dynamic Background
            PremiumDynamicBackground()
                .ignoresSafeArea()
            
            // Floating Particles System
            if showingParticles {
                ForEach(0..<30, id: \.self) { index in
                    PremiumFloatingParticle(index: index)
                        .opacity(particleOpacity)
                }
            }
            
            // Main Content Container
            VStack(spacing: 0) {
                Spacer()
                
                // Logo Section with Premium Effects
                ZStack {
                    // Expanding rings with glassmorphism
                    ForEach(0..<5) { index in
                        Circle()
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        themeManager.primary.opacity(0.3),
                                        Color.purple.opacity(0.2),
                                        Color.blue.opacity(0.1)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 2
                            )
                            .frame(width: 120 + CGFloat(index * 60))
                            .scaleEffect(ringExpansion)
                            .opacity(isAnimating ? 0.6 - Double(index) * 0.1 : 0)
                            .animation(
                                .easeInOut(duration: 3.0 + Double(index) * 0.5)
                                .repeatForever(autoreverses: true)
                                .delay(Double(index) * 0.2),
                                value: ringExpansion
                            )
                    }
                    
                    // Main logo container with glassmorphism
                    ZStack {
                        // Glassmorphism background
                        RoundedRectangle(cornerRadius: 40)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(0.25),
                                        Color.white.opacity(0.1),
                                        Color.clear
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 200, height: 200)
                            .overlay(
                                RoundedRectangle(cornerRadius: 40)
                                    .stroke(
                                        LinearGradient(
                                            colors: [
                                                Color.white.opacity(0.5),
                                                Color.clear
                                            ],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                        lineWidth: 1
                                    )
                            )
                            .background(.ultraThinMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 40))
                        
                        // Company Logo (Your PeerShare Logo with Camera Shutter Effect)
                        ZStack {
                            // Camera shutter effect rings
                            ForEach(0..<3) { index in
                                Circle()
                                    .stroke(
                                        LinearGradient(
                                            colors: [
                                                Color.white.opacity(0.8),
                                                Color.clear
                                            ],
                                            startPoint: .center,
                                            endPoint: .trailing
                                        ),
                                        lineWidth: 3
                                    )
                                    .frame(width: 160 + CGFloat(index * 20), height: 160 + CGFloat(index * 20))
                                    .opacity(cameraShutter ? 0.0 : 0.7)
                                    .scaleEffect(cameraShutter ? 1.5 : 1.0)
                                    .animation(
                                        .easeOut(duration: 0.6)
                                        .delay(Double(index) * 0.1),
                                        value: cameraShutter
                                    )
                            }
                            
                            Image("PeerShare 1")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 140, height: 140)
                                .scaleEffect(logoScale)
                                .opacity(logoOpacity)
                                .blur(radius: blurRadius)
                                .shadow(color: themeManager.primary.opacity(0.5), radius: 20, x: 0, y: 10)
                                .scaleEffect(cameraShutter ? 1.1 : 1.0)
                                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: cameraShutter)
                            
                            // Camera flash overlay
                            if cameraShutter {
                                RoundedRectangle(cornerRadius: 40)
                                    .fill(Color.white.opacity(0.8))
                                    .frame(width: 200, height: 200)
                                    .opacity(cameraShutter ? 1.0 : 0.0)
                                    .animation(.easeOut(duration: 0.2), value: cameraShutter)
                            }
                        }
                    }
                    .scaleEffect(pulseScale)
                    .shadow(color: themeManager.primary.opacity(0.3), radius: 30, x: 0, y: 15)
                    .overlay(
                        // Glow effect
                        RoundedRectangle(cornerRadius: 40)
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        themeManager.primary.opacity(glowIntensity),
                                        Color.purple.opacity(glowIntensity * 0.8),
                                        Color.blue.opacity(glowIntensity * 0.6)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 3
                            )
                            .frame(width: 200, height: 200)
                            .blur(radius: 5)
                    )
                }
                .onAppear {
                    startPremiumAnimations()
                }
                
                Spacer()
                    .frame(height: 80)
                
                // Premium Branding Section
                VStack(spacing: 32) {
                    // App Name with Gradient Text
                    Text("PeerShare")
                        .font(.system(size: 56, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [
                                    themeManager.primary,
                                    Color.purple,
                                    Color.blue,
                                    themeManager.primary
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .opacity(textOpacity)
                        .offset(y: brandingOffset)
                        .shadow(color: themeManager.primary.opacity(0.3), radius: 15, x: 0, y: 8)
                    
                    // Tagline with Typewriter Effect
                    PremiumTypewriterText(
                        text: "Capture • Share • Connect",
                        font: .system(size: 24, weight: .medium, design: .rounded),
                        color: themeManager.text.opacity(0.8)
                    )
                    .opacity(textOpacity)
                    .offset(y: brandingOffset * 0.6)
                    
                    // Premium Badge
                    HStack(spacing: 12) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.yellow, .orange],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        
                        Text("Premium Experience")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(themeManager.text)
                    }
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 25)
                            .fill(.ultraThinMaterial)
                            .overlay(
                                RoundedRectangle(cornerRadius: 25)
                                    .stroke(
                                        LinearGradient(
                                            colors: [
                                                Color.white.opacity(0.3),
                                                Color.clear
                                            ],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                        lineWidth: 1
                                    )
                            )
                    )
                    .shadow(color: themeManager.shadow.opacity(0.2), radius: 10, x: 0, y: 5)
                    .opacity(textOpacity)
                    .offset(y: brandingOffset * 0.4)
                }
                
                Spacer()
                
                // Premium Loading Section
                VStack(spacing: 24) {
                    // Circular Progress with Gradient
                    ZStack {
                        Circle()
                            .stroke(
                                themeManager.primary.opacity(0.2),
                                lineWidth: 4
                            )
                            .frame(width: 80, height: 80)
                        
                        Circle()
                            .trim(from: 0, to: progressValue)
                            .stroke(
                                LinearGradient(
                                    colors: [
                                        themeManager.primary,
                                        Color.purple,
                                        Color.blue
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                style: StrokeStyle(lineWidth: 4, lineCap: .round)
                            )
                            .frame(width: 80, height: 80)
                            .rotationEffect(.degrees(-90))
                            .animation(.easeInOut(duration: 2.5), value: progressValue)
                        
                        // Center sparkle
                        Image(systemName: "sparkles")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [themeManager.primary, Color.purple],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .scaleEffect(progressValue > 0.5 ? 1.2 : 0.8)
                            .animation(.spring(response: 0.5, dampingFraction: 0.6), value: progressValue)
                    }
                    
                    // Loading Text with Dots Animation
                    PremiumLoadingText()
                }
                .opacity(textOpacity)
                .offset(y: -brandingOffset * 0.3)
                
                Spacer()
                    .frame(height: 60)
            }
            .padding(.horizontal, 32)
        }
        .onAppear {
            showingParticles = true
            withAnimation(.easeInOut(duration: 4.0)) {
                isAnimating = true
            }
        }
    }
    
    private func startPremiumAnimations() {
        // Logo entrance animation
        withAnimation(.spring(response: 1.5, dampingFraction: 0.7).delay(0.5)) {
            logoScale = 1.0
            logoOpacity = 1.0
            blurRadius = 0
        }
        
        // Rotation animation
        withAnimation(.easeInOut(duration: 2.0).delay(0.8)) {
            logoRotation = 360
        }
        
        // Text animations
        withAnimation(.spring(response: 1.2, dampingFraction: 0.8).delay(1.2)) {
            textOpacity = 1.0
            brandingOffset = 0
        }
        
        // Particle animation
        withAnimation(.easeInOut(duration: 2.0).delay(1.5)) {
            particleOpacity = 1.0
        }
        
        // Progress animation
        withAnimation(.easeInOut(duration: 3.0).delay(2.0)) {
            progressValue = 1.0
        }
        
        // Continuous pulse animation
        withAnimation(.easeInOut(duration: 2.5).repeatForever(autoreverses: true)) {
            pulseScale = 1.05
        }
        
        // Ring expansion
        withAnimation(.easeInOut(duration: 2.0).delay(0.3)) {
            ringExpansion = 1.0
        }
        
        // Glow effect
        withAnimation(.easeInOut(duration: 2.0).repeatForever(autoreverses: true).delay(1.0)) {
            glowIntensity = 0.8
        }
        
        // Camera shutter effect (every 2 seconds for more realistic feel)
        Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { _ in
            withAnimation(.easeOut(duration: 0.6)) {
                cameraShutter = true
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                withAnimation(.easeOut(duration: 0.3)) {
                    cameraShutter = false
                }
            }
        }
    }
}

// MARK: - Premium Dynamic Background
struct PremiumDynamicBackground: View {
    @EnvironmentObject private var themeManager: ThemeManager
    @State private var gradientPhase: Double = 0
    @State private var meshOffset: CGFloat = 0
    
    var body: some View {
        ZStack {
            // Base gradient
            LinearGradient(
                gradient: Gradient(colors: [
                    themeManager.background,
                    themeManager.primary.opacity(0.05),
                    Color.purple.opacity(0.05),
                    Color.blue.opacity(0.03),
                    themeManager.background
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            
            // Animated mesh overlay
            ForEach(0..<3) { index in
                RadialGradient(
                    gradient: Gradient(colors: [
                        themeManager.primary.opacity(0.1),
                        Color.clear,
                        Color.purple.opacity(0.08),
                        Color.clear
                    ]),
                    center: UnitPoint(
                        x: 0.5 + cos(gradientPhase + Double(index) * 2.0) * 0.3,
                        y: 0.5 + sin(gradientPhase + Double(index) * 2.0) * 0.3
                    ),
                    startRadius: 100,
                    endRadius: 400
                )
                .opacity(0.6)
            }
            .onAppear {
                withAnimation(.linear(duration: 15).repeatForever(autoreverses: false)) {
                    gradientPhase = 4 * .pi
                }
            }
            
            // Subtle noise overlay
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.02),
                            Color.clear,
                            Color.white.opacity(0.01)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
    }
}

// MARK: - Premium Floating Particles
struct PremiumFloatingParticle: View {
    let index: Int
    @State private var position: CGPoint = CGPoint(x: 0, y: 0)
    @State private var opacity: Double = 0.3
    @State private var scale: CGFloat = 0.5
    @State private var rotation: Double = 0
    
    var body: some View {
        ZStack {
            // Particle with gradient
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.blue.opacity(0.6),
                            Color.purple.opacity(0.4),
                            Color.clear
                        ],
                        center: .center,
                        startRadius: 1,
                        endRadius: 8
                    )
                )
                .frame(width: CGFloat.random(in: 3...8), height: CGFloat.random(in: 3...8))
            
            // Sparkle effect
            if index % 5 == 0 {
                Image(systemName: "sparkle")
                    .font(.system(size: 6, weight: .bold))
                    .foregroundColor(.white.opacity(0.8))
                    .rotationEffect(.degrees(rotation))
            }
        }
        .scaleEffect(scale)
        .opacity(opacity)
        .position(position)
        .onAppear {
            let duration = Double.random(in: 4...12)
            let delay = Double(index) * 0.05
            
            withAnimation(.easeInOut(duration: duration).delay(delay).repeatForever(autoreverses: true)) {
                position = CGPoint(
                    x: CGFloat.random(in: 50...350),
                    y: CGFloat.random(in: 100...700)
                )
                opacity = Double.random(in: 0.2...0.8)
                scale = CGFloat.random(in: 0.3...1.2)
                rotation = Double.random(in: 0...360)
            }
        }
    }
}

// MARK: - Premium Typewriter Text
struct PremiumTypewriterText: View {
    let text: String
    let font: Font
    let color: Color
    
    @State private var displayedText = ""
    @State private var currentIndex = 0
    @State private var showCursor = true
    
    var body: some View {
        HStack(spacing: 0) {
            Text(displayedText)
                .font(font)
                .foregroundColor(color)
            
            if showCursor && currentIndex <= text.count {
                Text("|")
                    .font(font)
                    .foregroundColor(color.opacity(0.7))
                    .opacity(showCursor ? 1 : 0)
                    .animation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true), value: showCursor)
            }
        }
        .onAppear {
            startTyping()
            startCursorBlinking()
        }
    }
    
    private func startTyping() {
        Timer.scheduledTimer(withTimeInterval: 0.08, repeats: true) { timer in
            if currentIndex < text.count {
                let index = text.index(text.startIndex, offsetBy: currentIndex)
                displayedText = String(text[...index])
                currentIndex += 1
            } else {
                timer.invalidate()
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    showCursor = false
                }
            }
        }
    }
    
    private func startCursorBlinking() {
        Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
            showCursor.toggle()
        }
    }
}

// MARK: - Premium Loading Text
struct PremiumLoadingText: View {
    @EnvironmentObject private var themeManager: ThemeManager
    @State private var currentMessage = 0
    @State private var dots = ""
    
    private let messages = [
        "Initializing premium experience",
        "Loading your creative space",
        "Preparing camera features",
        "Setting up sharing tools",
        "Almost ready to capture"
    ]
    
    var body: some View {
        Text(messages[currentMessage] + dots)
            .font(.system(size: 16, weight: .medium))
            .foregroundColor(themeManager.text.opacity(0.7))
            .multilineTextAlignment(.center)
            .onAppear {
                startLoadingAnimation()
            }
    }
    
    private func startLoadingAnimation() {
        // Dots animation
        Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
            switch dots.count {
            case 0: dots = "."
            case 1: dots = ".."
            case 2: dots = "..."
            default: dots = ""
            }
        }
        
        // Message cycling
        Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { _ in
            withAnimation(.easeInOut(duration: 0.5)) {
                currentMessage = (currentMessage + 1) % messages.count
            }
        }
    }
}

#if DEBUG
struct SplashScreen_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            SplashScreen()
                .environmentObject(ThemeManager.shared)
                .previewDisplayName("Light Mode")
            
            SplashScreen()
                .environmentObject(ThemeManager.shared)
                .preferredColorScheme(.dark)
                .previewDisplayName("Dark Mode")
        }
    }
}
#endif
