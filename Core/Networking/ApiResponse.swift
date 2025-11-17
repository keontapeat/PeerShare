import Foundation

struct ApiResponse: Codable {
    let success: Bool
    let message: String
    
    // MARK: - Preview Helper
    static let mock = ApiResponse(success: true, message: "Operation completed successfully")
}

// End of file. No additional code.
