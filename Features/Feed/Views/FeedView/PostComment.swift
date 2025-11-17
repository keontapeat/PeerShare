import Foundation

struct statusPostComment: Identifiable {
    let id: String
    let userId: String
    let content: String
    let timestamp: Date
    
    init(id: String = UUID().uuidString,
         userId: String,
         content: String,
         timestamp: Date = Date()) {
        self.id = id
        self.userId = userId
        self.content = content
        self.timestamp = timestamp
    }
}
