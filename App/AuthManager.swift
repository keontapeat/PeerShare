import Foundation
import Combine

class AuthManager: ObservableObject {
    static let shared = AuthManager()
    
    @Published var currentUser: User?
    @Published var isAuthenticated = false
    @Published var isLoading = false
    @Published var error: String?
    
    private var cancellables = Set<AnyCancellable>()
    private let networkManager = NetworkManager.shared
    
    func signIn(username: String, password: String) async throws -> User {
        isLoading = true
        error = nil
        
        return try await withCheckedThrowingContinuation { continuation in
            let endpoint = Endpoint.login(username: username, password: password)
            networkManager.request(endpoint)
                .receive(on: DispatchQueue.main)
                .sink { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.error = error.localizedDescription
                        continuation.resume(throwing: error)
                    }
                } receiveValue: { [weak self] (user: User) in
                    self?.currentUser = user
                    self?.isAuthenticated = true
                    continuation.resume(returning: user)
                }
                .store(in: &cancellables)
        }
    }
    
    func signUp(username: String, email: String, password: String) async throws -> User {
        isLoading = true
        error = nil
        
        return try await withCheckedThrowingContinuation { continuation in
            let endpoint = Endpoint.signup(username: username, email: email, password: password)
            networkManager.request(endpoint)
                .receive(on: DispatchQueue.main)
                .sink { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.error = error.localizedDescription
                        continuation.resume(throwing: error)
                    }
                } receiveValue: { [weak self] (user: User) in
                    self?.currentUser = user
                    self?.isAuthenticated = true
                    continuation.resume(returning: user)
                }
                .store(in: &cancellables)
        }
    }
    
    func resetPassword(email: String) async throws -> ApiResponse {
        isLoading = true
        error = nil
        
        return try await withCheckedThrowingContinuation { continuation in
            let endpoint = Endpoint.resetPassword(email: email)
            networkManager.request(endpoint)
                .receive(on: DispatchQueue.main)
                .sink { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.error = error.localizedDescription
                        continuation.resume(throwing: error)
                    }
                } receiveValue: { (response: ApiResponse) in
                    continuation.resume(returning: response)
                }
                .store(in: &cancellables)
        }
    }
    
    func signOut() {
        currentUser = nil
        isAuthenticated = false
    }
    
    // MARK: - Dev Bypass
    func bypassLogin() {
        currentUser = User.mock
        isAuthenticated = true
    }
}

// MARK: - Preview Provider
#if DEBUG
extension AuthManager {
    static var preview: AuthManager {
        let manager = AuthManager()
        manager.currentUser = .mock
        manager.isAuthenticated = true
        return manager
    }
}
#endif

// End of file. No additional code.
