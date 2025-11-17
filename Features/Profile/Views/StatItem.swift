import SwiftUI

struct StatItem: View {
    let title: String
    let count: Int
    
    var body: some View {
        VStack(spacing: 4) {
            Text(String(count))
                .font(.title2)
                .fontWeight(.bold)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}

// Preview remains at the end
struct StatItem_Previews: PreviewProvider {
    static var previews: some View {
        StatItem(title: "Posts", count: 100)
    }
}

// End of file. No additional code.
