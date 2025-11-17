import SwiftUI

struct ProfileHeader: View {
    let user: User?
    
    var body: some View {
        VStack(spacing: 16) {
            if let urlString = user?.profilePictureURL?.absoluteString, let url = URL(string: urlString) {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 100, height: 100)
                        .clipShape(Circle())
                } placeholder: {
                    Circle()
                        .fill(Color.gray.opacity(0.2))
                        .frame(width: 100, height: 100)
                }
            } else {
                Circle()
                    .fill(Color.gray.opacity(0.2))
                    .frame(width: 100, height: 100)
            }
            
            VStack(spacing: 8) {
                Text(user?.name ?? "")  // Ensure 'name' property exists in User struct
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("@" + (user?.id ?? ""))
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            Button(action: {}) {
                Text("Edit Profile")
                    .font(.headline)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(10)
            }
            .padding(.horizontal)
        }
    }
}

// MARK: - Preview Provider
#if DEBUG
struct ProfileHeader_Previews: PreviewProvider {
    static var previews: some View {
        ProfileHeader(user: User.mock)
            .previewLayout(.sizeThatFits)
            .padding()
    }
}
#endif

// End of file. No additional code.
