import SwiftUI

struct ProfileImage: View {
    let imageName: String
    
    var body: some View {
        AsyncImage(url: URL(string: imageName)) { phase in
            switch phase {
            case .empty:
                ProgressView()
            case .success(let image):
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .clipShape(Circle())
            case .failure:
                Image(systemName: "person.circle.fill")
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .foregroundColor(.gray)
            @unknown default:
                EmptyView()
            }
        }
    }
}

#if DEBUG
struct ProfileImage_Previews: PreviewProvider {
    static var previews: some View {
        ProfileImage(imageName: "test_profile")
            .frame(width: 50, height: 50)
    }
}
#endif

// End of file. No additional code.//
//  ProfileImage.swift
//  PeerShare
//
//  Created by Keonta  on 2/21/25.
//

