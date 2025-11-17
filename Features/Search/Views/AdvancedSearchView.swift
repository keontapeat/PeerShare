import SwiftUI

struct AdvancedSearchView: View {
    @EnvironmentObject private var themeManager: ThemeManager
    @StateObject private var searchViewModel = SearchViewModel()
    @State private var searchText = ""
    @State private var selectedFilter: SearchFilter = .all
    @State private var showingFilters = false
    @State private var recentSearches: [String] = []
    @State private var isSearching = false
    @FocusState private var isSearchFocused: Bool
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Advanced Search Header
                searchHeader
                
                // Search Results or Suggestions
                if searchText.isEmpty {
                    searchSuggestions
                } else {
                    searchResults
                }
            }
            .background(themeManager.background)
            .navigationBarHidden(true)
        }
        .onAppear {
            loadRecentSearches()
        }
    }
    
    // MARK: - Search Header
    private var searchHeader: some View {
        VStack(spacing: 16) {
            // Top Navigation
            HStack {
                Button(action: {
                    // Go back
                }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(themeManager.text)
                }
                
                Spacer()
                
                Text("Search")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(themeManager.text)
                
                Spacer()
                
                Button(action: {
                    showingFilters.toggle()
                }) {
                    Image(systemName: "line.3.horizontal.decrease.circle")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(themeManager.primary)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 50)
            
            // Search Bar with AI Suggestions
            HStack(spacing: 12) {
                HStack(spacing: 12) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(themeManager.secondaryText)
                    
                    TextField("Search users, posts, hashtags...", text: $searchText)
                        .textFieldStyle(PlainTextFieldStyle())
                        .font(.system(size: 16))
                        .focused($isSearchFocused)
                        .submitLabel(.search)
                        .onSubmit {
                            performSearch()
                        }
                        .onChange(of: searchText) { _, newValue in
                            searchViewModel.updateQuery(newValue)
                        }
                    
                    if !searchText.isEmpty {
                        Button(action: {
                            searchText = ""
                            searchViewModel.clearResults()
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 16))
                                .foregroundColor(themeManager.secondaryText)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(themeManager.cardBackground)
                .cornerRadius(25)
                .shadow(color: themeManager.shadow, radius: 4, x: 0, y: 2)
                
                // Voice Search Button
                Button(action: {
                    // Implement voice search
                }) {
                    Image(systemName: "mic.fill")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(themeManager.primary)
                        .frame(width: 44, height: 44)
                        .background(themeManager.primary.opacity(0.1))
                        .clipShape(Circle())
                }
            }
            .padding(.horizontal, 20)
            
            // Search Filters
            if showingFilters {
                searchFilters
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .background(themeManager.cardBackground)
        .clipShape(
            .rect(
                topLeadingRadius: 0,
                bottomLeadingRadius: 20,
                bottomTrailingRadius: 20,
                topTrailingRadius: 0
            )
        )
        .shadow(color: themeManager.shadow, radius: 8, x: 0, y: 4)
    }
    
    // MARK: - Search Filters
    private var searchFilters: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(SearchFilter.allCases, id: \.self) { filter in
                    Button(action: {
                        selectedFilter = filter
                        searchViewModel.updateFilter(filter)
                    }) {
                        HStack(spacing: 8) {
                            Image(systemName: filter.icon)
                                .font(.system(size: 14, weight: .medium))
                            
                            Text(filter.title)
                                .font(.system(size: 14, weight: .medium))
                        }
                        .foregroundColor(selectedFilter == filter ? .white : themeManager.text)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(
                            selectedFilter == filter ? 
                            themeManager.primary : 
                            themeManager.background
                        )
                        .cornerRadius(20)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding(.horizontal, 20)
        }
        .padding(.bottom, 16)
    }
    
    // MARK: - Search Suggestions
    private var searchSuggestions: some View {
        ScrollView {
            LazyVStack(spacing: 20) {
                // AI-Powered Suggestions
                aiSuggestions
                
                // Recent Searches
                if !recentSearches.isEmpty {
                    recentSearchesSection
                }
                
                // Trending
                trendingSection
                
                // Popular Users
                popularUsersSection
            }
            .padding(.top, 20)
        }
    }
    
    // MARK: - AI Suggestions
    private var aiSuggestions: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "sparkles")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.purple)
                
                Text("AI Suggestions")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(themeManager.text)
                
                Spacer()
            }
            .padding(.horizontal, 20)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(mockAISuggestions, id: \.self) { suggestion in
                        Button(action: {
                            searchText = suggestion
                            performSearch()
                        }) {
                            HStack(spacing: 8) {
                                Image(systemName: "sparkles")
                                    .font(.system(size: 12))
                                    .foregroundColor(.purple)
                                
                                Text(suggestion)
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(themeManager.text)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(
                                LinearGradient(
                                    colors: [Color.purple.opacity(0.1), Color.blue.opacity(0.1)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(20)
                            .overlay(
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(Color.purple.opacity(0.3), lineWidth: 1)
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }
    
    // MARK: - Recent Searches
    private var recentSearchesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Recent Searches")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(themeManager.text)
                
                Spacer()
                
                Button(action: {
                    recentSearches.removeAll()
                    saveRecentSearches()
                }) {
                    Text("Clear All")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(themeManager.primary)
                }
            }
            .padding(.horizontal, 20)
            
            ForEach(recentSearches.prefix(5), id: \.self) { search in
                Button(action: {
                    searchText = search
                    performSearch()
                }) {
                    HStack(spacing: 12) {
                        Image(systemName: "clock")
                            .font(.system(size: 16))
                            .foregroundColor(themeManager.secondaryText)
                        
                        Text(search)
                            .font(.system(size: 16))
                            .foregroundColor(themeManager.text)
                        
                        Spacer()
                        
                        Button(action: {
                            removeRecentSearch(search)
                        }) {
                            Image(systemName: "xmark")
                                .font(.system(size: 14))
                                .foregroundColor(themeManager.secondaryText)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(themeManager.cardBackground)
                    .cornerRadius(12)
                    .shadow(color: themeManager.shadow, radius: 2, x: 0, y: 1)
                }
                .buttonStyle(PlainButtonStyle())
                .padding(.horizontal, 20)
            }
        }
    }
    
    // MARK: - Trending Section
    private var trendingSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "flame.fill")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.orange)
                
                Text("Trending")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(themeManager.text)
                
                Spacer()
            }
            .padding(.horizontal, 20)
            
            ForEach(mockTrendingItems, id: \.id) { item in
                TrendingItemView(item: item)
                    .padding(.horizontal, 20)
            }
        }
    }
    
    // MARK: - Popular Users Section
    private var popularUsersSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: "person.2.fill")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.blue)
                
                Text("Popular Users")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(themeManager.text)
                
                Spacer()
            }
            .padding(.horizontal, 20)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(mockPopularUsers, id: \.id) { user in
                        PopularUserCard(user: user)
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }
    
    // MARK: - Search Results
    private var searchResults: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                if searchViewModel.isLoading {
                    ProgressView()
                        .frame(height: 200)
                } else if searchViewModel.results.isEmpty {
                    EmptySearchResults(query: searchText)
                } else {
                    ForEach(searchViewModel.results) { result in
                        SearchResultCard(result: result)
                            .padding(.horizontal, 20)
                    }
                }
            }
            .padding(.top, 20)
        }
    }
    
    // MARK: - Helper Methods
    private func performSearch() {
        guard !searchText.isEmpty else { return }
        
        isSearchFocused = false
        addToRecentSearches(searchText)
        searchViewModel.performSearch(searchText, filter: selectedFilter)
    }
    
    private func loadRecentSearches() {
        recentSearches = UserDefaults.standard.stringArray(forKey: "recentSearches") ?? []
    }
    
    private func saveRecentSearches() {
        UserDefaults.standard.set(recentSearches, forKey: "recentSearches")
    }
    
    private func addToRecentSearches(_ search: String) {
        recentSearches.removeAll { $0 == search }
        recentSearches.insert(search, at: 0)
        if recentSearches.count > 10 {
            recentSearches.removeLast()
        }
        saveRecentSearches()
    }
    
    private func removeRecentSearch(_ search: String) {
        recentSearches.removeAll { $0 == search }
        saveRecentSearches()
    }
    
    // MARK: - Mock Data
    private var mockAISuggestions: [String] {
        ["Photography tips", "Trending dances", "Food recipes", "Travel vlogs", "Tech reviews"]
    }
    
    private var mockTrendingItems: [TrendingItem] {
        [
            TrendingItem(id: "1", title: "#ShotByKeonta", subtitle: "125K posts", icon: "camera.fill"),
            TrendingItem(id: "2", title: "#FlintMichigan", subtitle: "89K posts", icon: "location.fill"),
            TrendingItem(id: "3", title: "#Videography", subtitle: "256K posts", icon: "video.fill")
        ]
    }
    
    private var mockPopularUsers: [PopularUser] {
        [
            PopularUser(id: "1", username: "creative_studio", displayName: "Creative Studio", profileImage: "friend_profile", isVerified: true),
            PopularUser(id: "2", username: "photo_master", displayName: "Photo Master", profileImage: "friend_profile2", isVerified: false),
            PopularUser(id: "3", username: "video_creator", displayName: "Video Creator", profileImage: "friend_profile3", isVerified: true)
        ]
    }
}

// MARK: - Supporting Views
struct TrendingItemView: View {
    let item: TrendingItem
    @EnvironmentObject private var themeManager: ThemeManager
    
    var body: some View {
        Button(action: {
            // Handle trending item tap
        }) {
            HStack(spacing: 12) {
                Image(systemName: item.icon)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.orange)
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(themeManager.text)
                    
                    Text(item.subtitle)
                        .font(.system(size: 14))
                        .foregroundColor(themeManager.secondaryText)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14))
                    .foregroundColor(themeManager.secondaryText)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(themeManager.cardBackground)
            .cornerRadius(12)
            .shadow(color: themeManager.shadow, radius: 2, x: 0, y: 1)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct PopularUserCard: View {
    let user: PopularUser
    @EnvironmentObject private var themeManager: ThemeManager
    
    var body: some View {
        VStack(spacing: 12) {
            ZStack {
                Image(user.profileImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 60, height: 60)
                    .clipShape(Circle())
                
                if user.isVerified {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.system(size: 18))
                        .foregroundColor(.blue)
                        .background(Circle().fill(Color.white))
                        .offset(x: 20, y: 20)
                }
            }
            
            VStack(spacing: 4) {
                Text(user.displayName)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(themeManager.text)
                    .lineLimit(1)
                
                Text("@\(user.username)")
                    .font(.system(size: 12))
                    .foregroundColor(themeManager.secondaryText)
                    .lineLimit(1)
            }
            
            Button(action: {
                // Handle follow action
            }) {
                Text("Follow")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 6)
                    .background(themeManager.primary)
                    .cornerRadius(15)
            }
        }
        .frame(width: 120)
        .padding(.vertical, 12)
        .background(themeManager.cardBackground)
        .cornerRadius(12)
        .shadow(color: themeManager.shadow, radius: 2, x: 0, y: 1)
    }
}

struct SearchResultCard: View {
    let result: SearchResult
    @EnvironmentObject private var themeManager: ThemeManager
    
    var body: some View {
        HStack(spacing: 12) {
            AsyncImage(url: URL(string: result.imageURL)) { image in
                image
                    .resizable()
                    .scaledToFill()
            } placeholder: {
                Rectangle()
                    .fill(themeManager.cardBackground)
            }
            .frame(width: 50, height: 50)
            .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 4) {
                Text(result.title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(themeManager.text)
                
                Text(result.subtitle)
                    .font(.system(size: 14))
                    .foregroundColor(themeManager.secondaryText)
            }
            
            Spacer()
            
            Image(systemName: result.type.icon)
                .font(.system(size: 16))
                .foregroundColor(themeManager.secondaryText)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(themeManager.cardBackground)
        .cornerRadius(12)
        .shadow(color: themeManager.shadow, radius: 2, x: 0, y: 1)
    }
}

struct EmptySearchResults: View {
    let query: String
    @EnvironmentObject private var themeManager: ThemeManager
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 60))
                .foregroundColor(themeManager.secondaryText)
            
            VStack(spacing: 8) {
                Text("No results for '\(query)'")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(themeManager.text)
                
                Text("Try searching for something else")
                    .font(.system(size: 14))
                    .foregroundColor(themeManager.secondaryText)
            }
        }
        .padding(.vertical, 60)
    }
}

// MARK: - Supporting Types
enum SearchFilter: String, CaseIterable {
    case all = "All"
    case users = "Users"
    case posts = "Posts"
    case hashtags = "Hashtags"
    case places = "Places"
    
    var title: String { rawValue }
    
    var icon: String {
        switch self {
        case .all: return "square.grid.2x2"
        case .users: return "person.2"
        case .posts: return "photo"
        case .hashtags: return "number"
        case .places: return "location"
        }
    }
}

struct TrendingItem: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let icon: String
}

struct PopularUser: Identifiable {
    let id: String
    let username: String
    let displayName: String
    let profileImage: String
    let isVerified: Bool
}

struct SearchResult: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let imageURL: String
    let type: SearchResultType
    
    enum SearchResultType {
        case user
        case post
        case hashtag
        case place
        
        var icon: String {
            switch self {
            case .user: return "person.circle"
            case .post: return "photo"
            case .hashtag: return "number"
            case .place: return "location"
            }
        }
    }
}

// MARK: - Search View Model
@MainActor
class SearchViewModel: ObservableObject {
    @Published var results: [SearchResult] = []
    @Published var isLoading = false
    @Published var currentQuery = ""
    @Published var currentFilter: SearchFilter = .all
    
    func updateQuery(_ query: String) {
        currentQuery = query
        
        if !query.isEmpty {
            performSearch(query, filter: currentFilter)
        } else {
            results.removeAll()
        }
    }
    
    func updateFilter(_ filter: SearchFilter) {
        currentFilter = filter
        
        if !currentQuery.isEmpty {
            performSearch(currentQuery, filter: filter)
        }
    }
    
    func performSearch(_ query: String, filter: SearchFilter) {
        isLoading = true
        
        // Simulate API call
        Task {
            try? await Task.sleep(nanoseconds: 500_000_000)
            
            await MainActor.run {
                self.results = mockSearchResults(for: query, filter: filter)
                self.isLoading = false
            }
        }
    }
    
    func clearResults() {
        results.removeAll()
        currentQuery = ""
    }
    
    private func mockSearchResults(for query: String, filter: SearchFilter) -> [SearchResult] {
        // Mock search results
        return [
            SearchResult(
                id: "1",
                title: "Shot By Keonta",
                subtitle: "Photographer & Videographer",
                imageURL: "user-profile-image",
                type: .user
            ),
            SearchResult(
                id: "2",
                title: "#\(query)",
                subtitle: "125K posts",
                imageURL: "friend_post",
                type: .hashtag
            ),
            SearchResult(
                id: "3",
                title: "Amazing \(query) content",
                subtitle: "2 hours ago",
                imageURL: "friend_post2",
                type: .post
            )
        ]
    }
}

#if DEBUG
struct AdvancedSearchView_Previews: PreviewProvider {
    static var previews: some View {
        AdvancedSearchView()
            .environmentObject(ThemeManager.shared)
    }
}
#endif