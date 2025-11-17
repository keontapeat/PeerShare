import Foundation

enum Endpoint {
    case getUserPosts
    case getUserStats
    case createPost(content: String)
    case login(username: String, password: String)
    case signup(username: String, email: String, password: String)
    case resetPassword(email: String)
    
    var path: String {
        switch self {
        case .getUserPosts:
            return "/api/user/posts"
        case .getUserStats:
            return "/api/user/stats"
        case .createPost:
            return "/api/posts"
        case .login:
            return "/api/auth/login"
        case .signup:
            return "/api/auth/signup"
        case .resetPassword:
            return "/api/auth/reset-password"
        }
    }
    
    var method: HTTPMethod {
        switch self {
        case .getUserPosts, .getUserStats:
            return .GET
        case .createPost, .login, .signup, .resetPassword:
            return .POST
        }
    }
    
    var url: URL? {
        let baseURL = "https://your-api-base-url.com"
        return URL(string: baseURL + path)
    }
    
    var body: [String: Any]? {
        switch self {
        case .createPost(let content):
            return ["content": content]
        case .login(let username, let password):
            return ["username": username, "password": password]
        case .signup(let username, let email, let password):
            return ["username": username, "email": email, "password": password]
        case .resetPassword(let email):
            return ["email": email]
        default:
            return nil
        }
    }
}

enum HTTPMethod: String {
    case GET = "GET"
    case POST = "POST"
    case PUT = "PUT"
    case DELETE = "DELETE"
}

// End of file. No additional code.
