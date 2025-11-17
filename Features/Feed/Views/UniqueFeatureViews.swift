import SwiftUI

// MARK: - 🔥 VIBE CHECK VIEW 🔥
struct VibeCheckView: View {
    @State private var selectedVibe: VibeType = .hype
    @State private var currentVibeCheck: VibeCheck?
    @State private var showingVibeSelector = false
    @EnvironmentObject private var themeManager: ThemeManager
    @Namespace private var vibeAnimation
    
    var body: some View {
        NavigationView {
            ZStack {
                // Animated background based on vibe
                animatedVibeBackground
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Current Vibe Display
                    currentVibeCard
                        .padding(.top, 20)
                        .padding(.horizontal, 20)
                    
                    // Vibe Streak
                    vibeStreakCard
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                    
                    // Vibe Grid Selector
                    ScrollView {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                            ForEach(VibeType.allCases, id: \.self) { vibe in
                                VibeCard(vibe: vibe, isSelected: selectedVibe == vibe) {
                                    withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                                        selectedVibe = vibe
                                        setVibe(vibe)
                                    }
                                }
                                .matchedGeometryEffect(id: vibe, in: vibeAnimation)
                            }
                        }
                        .padding(20)
                    }
                }
            }
            .navigationTitle("Vibe Check")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingVibeSelector = false }) {
                        Text("Done")
                            .fontWeight(.semibold)
                    }
                }
            }
        }
    }
    
    private var animatedVibeBackground: some View {
        LinearGradient(
            colors: selectedVibe.gradient,
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .opacity(0.15)
        .animation(.easeInOut(duration: 0.8), value: selectedVibe)
    }
    
    private var currentVibeCard: some View {
        VStack(spacing: 16) {
            Text("Current Vibe")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(themeManager.secondaryText)
            
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: selectedVibe.gradient,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 120, height: 120)
                    .shadow(color: selectedVibe.gradient.first!.opacity(0.5), radius: 20, x: 0, y: 10)
                
                VStack(spacing: 8) {
                    Text(selectedVibe.rawValue.dropFirst(2))
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text(selectedVibe.description)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white.opacity(0.9))
                }
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(themeManager.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: themeManager.shadow, radius: 12, x: 0, y: 4)
    }
    
    private var vibeStreakCard: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Vibe Streak")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(themeManager.secondaryText)
                
                HStack(spacing: 6) {
                    Text("\(currentVibeCheck?.vibeStreak ?? 1)")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(.orange)
                    
                    Image(systemName: "flame.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.orange)
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("Expires in")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(themeManager.secondaryText)
                
                if let expiresAt = currentVibeCheck?.expiresAt {
                    Text(expiresAt, style: .timer)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(themeManager.text)
                } else {
                    Text("4:00:00")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(themeManager.text)
                }
            }
        }
        .padding(16)
        .background(themeManager.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: themeManager.shadow, radius: 8, x: 0, y: 2)
    }
    
    private func setVibe(_ vibe: VibeType) {
        currentVibeCheck = VibeCheck(
            userId: "currentUser",
            currentVibe: vibe,
            vibeStreak: (currentVibeCheck?.vibeStreak ?? 0) + 1
        )
        
        // Haptic feedback
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
    }
}

// MARK: - Vibe Card
struct VibeCard: View {
    let vibe: VibeType
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                Text(String(vibe.rawValue.prefix(2)))
                    .font(.system(size: 40))
                
                Text(vibe.rawValue.dropFirst(2))
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
                
                Text(vibe.description)
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .background(
                ZStack {
                    if isSelected {
                        LinearGradient(
                            colors: vibe.gradient,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        .opacity(0.2)
                    } else {
                        Color(.systemGray6)
                    }
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(
                        isSelected ?
                        LinearGradient(
                            colors: vibe.gradient,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ) :
                        LinearGradient(colors: [.clear], startPoint: .top, endPoint: .bottom),
                        lineWidth: 3
                    )
            )
            .scaleEffect(isSelected ? 1.05 : 1.0)
            .shadow(color: isSelected ? vibe.gradient.first!.opacity(0.3) : .clear, radius: 12, x: 0, y: 4)
        }
        .buttonStyle(PlainButtonStyle())
        .animation(.spring(response: 0.4, dampingFraction: 0.7), value: isSelected)
    }
}

// MARK: - 💪 FLEX POINTS VIEW 💪
struct FlexPointsView: View {
    @State private var flexPoints = FlexPoints.mockFlexPoints
    @EnvironmentObject private var themeManager: ThemeManager
    @State private var showingBadges = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Level Progress Card
                    levelProgressCard
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                    
                    // Stats Grid
                    statsGrid
                        .padding(.horizontal, 20)
                    
                    // Badges Section
                    badgesSection
                        .padding(.horizontal, 20)
                    
                    // Leaderboard Rank
                    leaderboardCard
                        .padding(.horizontal, 20)
                        .padding(.bottom, 100)
                }
            }
            .background(themeManager.background)
            .navigationTitle("Flex Points")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    private var levelProgressCard: some View {
        VStack(spacing: 16) {
            // Level Badge
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.purple, .pink, .orange],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 100, height: 100)
                    .shadow(color: .purple.opacity(0.5), radius: 20, x: 0, y: 10)
                
                VStack(spacing: 4) {
                    Text("LEVEL")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white.opacity(0.8))
                    
                    Text("\(flexPoints.level)")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                }
            }
            
            // Rank
            Text(flexPoints.rank)
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(themeManager.text)
            
            // Progress Bar
            VStack(spacing: 8) {
                HStack {
                    Text("\(flexPoints.currentLevelPoints) / \(flexPoints.nextLevelPoints) XP")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(themeManager.secondaryText)
                    
                    Spacer()
                    
                    Text("\(Int(Double(flexPoints.currentLevelPoints) / Double(flexPoints.nextLevelPoints) * 100))%")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(themeManager.primary)
                }
                
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.gray.opacity(0.2))
                            .frame(height: 12)
                        
                        RoundedRectangle(cornerRadius: 10)
                            .fill(
                                LinearGradient(
                                    colors: [.purple, .pink],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(
                                width: geometry.size.width * (Double(flexPoints.currentLevelPoints) / Double(flexPoints.nextLevelPoints)),
                                height: 12
                            )
                    }
                }
                .frame(height: 12)
            }
        }
        .padding(24)
        .background(themeManager.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: themeManager.shadow, radius: 12, x: 0, y: 4)
    }
    
    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
            StatCard(
                title: "Total Points",
                value: "\(flexPoints.totalPoints)",
                icon: "star.fill",
                color: .orange
            )
            
            StatCard(
                title: "Global Rank",
                value: "Top \(Int(flexPoints.percentile))%",
                icon: "trophy.fill",
                color: .yellow
            )
            
            StatCard(
                title: "Badges",
                value: "\(flexPoints.badges.count)",
                icon: "shield.fill",
                color: .blue
            )
            
            StatCard(
                title: "Next Level",
                value: "\(flexPoints.nextLevelPoints - flexPoints.currentLevelPoints) XP",
                icon: "arrow.up.circle.fill",
                color: .green
            )
        }
    }
    
    private var badgesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Badges")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(themeManager.text)
                
                Spacer()
                
                Button(action: { showingBadges = true }) {
                    Text("View All")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.blue)
                }
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(flexPoints.badges) { badge in
                        BadgeCard(badge: badge)
                    }
                }
            }
        }
    }
    
    private var leaderboardCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Leaderboard")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(themeManager.text)
            
            VStack(spacing: 12) {
                LeaderboardRow(rank: 1, name: "top_dawg", points: 8542, isCurrentUser: false)
                LeaderboardRow(rank: 2, name: "flex_king", points: 7234, isCurrentUser: false)
                LeaderboardRow(rank: 3, name: "You", points: flexPoints.totalPoints, isCurrentUser: true)
                LeaderboardRow(rank: 4, name: "grind_time", points: 2103, isCurrentUser: false)
            }
            .padding(16)
            .background(themeManager.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: themeManager.shadow, radius: 8, x: 0, y: 2)
        }
    }
}

struct BadgeCard: View {
    let badge: FlexBadge
    
    var rarityColor: Color {
        switch badge.rarity {
        case .common: return .gray
        case .rare: return .blue
        case .epic: return .purple
        case .legendary: return .orange
        }
    }
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(rarityColor.opacity(0.2))
                    .frame(width: 70, height: 70)
                
                Text(badge.emoji)
                    .font(.system(size: 32))
            }
            
            Text(badge.name)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.primary)
                .lineLimit(1)
            
            Text(badge.rarity.rawValue.capitalized)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(rarityColor)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(rarityColor.opacity(0.2))
                .clipShape(Capsule())
        }
        .frame(width: 100)
    }
}

struct LeaderboardRow: View {
    let rank: Int
    let name: String
    let points: Int
    let isCurrentUser: Bool
    
    var body: some View {
        HStack(spacing: 16) {
            // Rank
            ZStack {
                Circle()
                    .fill(rankColor.opacity(0.2))
                    .frame(width: 40, height: 40)
                
                Text("\(rank)")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(rankColor)
            }
            
            // Name
            Text(name)
                .font(.system(size: 16, weight: isCurrentUser ? .bold : .medium))
                .foregroundColor(isCurrentUser ? .blue : .primary)
            
            Spacer()
            
            // Points
            HStack(spacing: 4) {
                Image(systemName: "star.fill")
                    .font(.system(size: 12))
                    .foregroundColor(.orange)
                
                Text("\(points)")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(isCurrentUser ? Color.blue.opacity(0.1) : Color.clear)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
    
    private var rankColor: Color {
        switch rank {
        case 1: return .yellow
        case 2: return .gray
        case 3: return .orange
        default: return .blue
        }
    }
}

// MARK: - ✨ AURA SCORE VIEW ✨
struct AuraScoreView: View {
    @State private var auraScore = AuraScore.mockAura
    @EnvironmentObject private var themeManager: ThemeManager
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Main Aura Score
                    auraScoreCard
                        .padding(.horizontal, 20)
                        .padding(.top, 20)
                    
                    // Breakdown Chart
                    auraBreakdown
                        .padding(.horizontal, 20)
                    
                    // Tips to Improve
                    improvementTips
                        .padding(.horizontal, 20)
                        .padding(.bottom, 100)
                }
            }
            .background(themeManager.background)
            .navigationTitle("Aura Score")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    private var auraScoreCard: some View {
        VStack(spacing: 20) {
            // Aura Circle
            ZStack {
                // Background circles
                ForEach(0..<3) { index in
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [.purple.opacity(0.3), .pink.opacity(0.3)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 2
                        )
                        .frame(width: 180 + CGFloat(index * 20), height: 180 + CGFloat(index * 20))
                        .opacity(0.3)
                }
                
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.purple, .pink, .orange],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 160, height: 160)
                    .shadow(color: .purple.opacity(0.5), radius: 30, x: 0, y: 15)
                
                VStack(spacing: 8) {
                    Text("\(Int(auraScore.totalScore))")
                        .font(.system(size: 52, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text(auraScore.auraLevel)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white.opacity(0.9))
                }
            }
            
            // Trend Indicator
            HStack(spacing: 8) {
                Text(auraScore.trend.rawValue)
                    .font(.system(size: 24))
                
                Text(auraScore.trend.rawValue == "🚀" ? "Surging!" : "Growing")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(themeManager.text)
            }
        }
        .padding(32)
        .background(themeManager.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: themeManager.shadow, radius: 16, x: 0, y: 8)
    }
    
    private var auraBreakdown: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Score Breakdown")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(themeManager.text)
            
            VStack(spacing: 16) {
                AuraMetricBar(title: "Authenticity", value: auraScore.authenticity, color: .blue)
                AuraMetricBar(title: "Creativity", value: auraScore.creativity, color: .purple)
                AuraMetricBar(title: "Influence", value: auraScore.influence, color: .orange)
                AuraMetricBar(title: "Consistency", value: auraScore.consistency, color: .green)
                AuraMetricBar(title: "Community", value: auraScore.community, color: .pink)
            }
            .padding(20)
            .background(themeManager.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: themeManager.shadow, radius: 8, x: 0, y: 2)
        }
    }
    
    private var improvementTips: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("How to Improve")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(themeManager.text)
            
            VStack(spacing: 12) {
                TipCard(
                    icon: "star.fill",
                    title: "Post Consistently",
                    description: "Share content regularly to boost your consistency score",
                    color: .green
                )
                
                TipCard(
                    icon: "heart.fill",
                    title: "Engage Authentically",
                    description: "Meaningful interactions increase your authenticity",
                    color: .red
                )
                
                TipCard(
                    icon: "paintbrush.fill",
                    title: "Be Creative",
                    description: "Try new formats and unique content styles",
                    color: .purple
                )
            }
        }
    }
}

struct AuraMetricBar: View {
    let title: String
    let value: Double
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.primary)
                
                Spacer()
                
                Text("\(Int(value))/100")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(color)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 10)
                    
                    RoundedRectangle(cornerRadius: 8)
                        .fill(color)
                        .frame(width: geometry.size.width * (value / 100), height: 10)
                }
            }
            .frame(height: 10)
        }
    }
}

struct TipCard: View {
    let icon: String
    let title: String
    let description: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.2))
                    .frame(width: 50, height: 50)
                
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(color)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
                
                Text(description)
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            
            Spacer()
        }
        .padding(16)
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Stat Card (Reusable)
struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 28))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(.primary)
            
            Text(title)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
}

