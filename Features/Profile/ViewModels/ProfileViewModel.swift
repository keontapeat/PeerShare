import Foundation
import Combine
import SwiftUI

@MainActor
class ProfileViewModel: ObservableObject {
    @Published var userPosts: [Post] = []
    @Published var postsCount = 0
    @Published var followersCount = 0
    @Published var followingCount = 0
    @Published var isLoading = false
    @Published var error: String?
    
    private var cancellables = Set<AnyCancellable>()
    private let networkManager = NetworkManager.shared
    
    init() {
        fetchUserPosts()
        fetchUserStats()
    }
    
    func fetchUserPosts() {
        isLoading = true
        error = nil
        
        let endpoint = Endpoint.getUserPosts
        networkManager.request(endpoint)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    self?.error = error.localizedDescription
                }
            } receiveValue: { [weak self] (posts: [Post]) in
                self?.userPosts = posts
                self?.postsCount = posts.count
            }
            .store(in: &cancellables)
    }
    
    func fetchUserStats() {
        let endpoint = Endpoint.getUserStats
        networkManager.request(endpoint)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case .failure(let error) = completion {
                    self?.error = error.localizedDescription
                }
            } receiveValue: { [weak self] (response: UserStats) in
                self?.followersCount = response.followersCount
                self?.followingCount = response.followingCount
            }
            .store(in: &cancellables)
    }
}

// MARK: - Preview Provider
#if DEBUG
extension ProfileViewModel {
    static var preview: ProfileViewModel {
        let viewModel = ProfileViewModel()
        viewModel.userPosts = [Post.mockPost]
        viewModel.followersCount = 100
        viewModel.followingCount = 50
        return viewModel
    }
}
#endif

// Make sure to check that 'Post' is not declared in any other file or in multiple locations, which can cause ambiguity.
// Check any import statements and existing classes in the project to resolve type ambiguity issues.

// End of file. No additional code.\
