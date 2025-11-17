import Foundation
import Combine
import SwiftUI

class CreatePostViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var error: String?
    @Published var postCreated = false
    
    private var cancellables = Set<AnyCancellable>()
    private let networkManager = NetworkManager.shared
    
    func createPost(content: String, image: Image?) async {
        isLoading = true
        error = nil
        
        let endpoint = Endpoint.createPost(content: content)
        networkManager.request(endpoint)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case .failure(let error) = completion {
                    self?.error = error.localizedDescription
                }
            } receiveValue: { [weak self] (response: ApiResponse) in
                self?.postCreated = response.success
                if !response.success {
                    self?.error = response.message
                }
            }
            .store(in: &cancellables)
    }
}

// MARK: - Preview Provider
#if DEBUG
extension CreatePostViewModel {
    static var preview: CreatePostViewModel {
        let viewModel = CreatePostViewModel()
        return viewModel
    }
}
#endif

// End of file. No additional code.
