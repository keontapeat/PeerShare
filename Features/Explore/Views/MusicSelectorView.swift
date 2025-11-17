import SwiftUI
import AVFoundation

struct MusicSelectorView: View {
    @Binding var selectedMusic: MusicTrack?
    
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    @State private var selectedCategory: MusicCategory = .trending
    @State private var isPlaying = false
    @State private var currentTrack: MusicTrack?
    @State private var audioPlayer: AVAudioPlayer?
    
    enum MusicCategory: String, CaseIterable {
        case trending = "Trending"
        case pop = "Pop"
        case hiphop = "Hip-Hop"
        case rock = "Rock"
        case electronic = "Electronic"
        case indie = "Indie"
        case classical = "Classical"
        
        var icon: String {
            switch self {
            case .trending: return "flame.fill"
            case .pop: return "heart.fill"
            case .hiphop: return "music.mic"
            case .rock: return "guitars.fill"
            case .electronic: return "waveform"
            case .indie: return "music.note.list"
            case .classical: return "music.quarternote.3"
            }
        }
    }
    
    private var sampleTracks: [MusicTrack] {
        [
            MusicTrack(id: "1", title: "Blinding Lights", artist: "The Weeknd", duration: 200, audioURL: URL(string: "https://example.com/audio1")!),
            MusicTrack(id: "2", title: "Watermelon Sugar", artist: "Harry Styles", duration: 174, audioURL: URL(string: "https://example.com/audio2")!),
            MusicTrack(id: "3", title: "Levitating", artist: "Dua Lipa", duration: 203, audioURL: URL(string: "https://example.com/audio3")!),
            MusicTrack(id: "4", title: "good 4 u", artist: "Olivia Rodrigo", duration: 178, audioURL: URL(string: "https://example.com/audio4")!),
            MusicTrack(id: "5", title: "Stay", artist: "The Kid LAROI, Justin Bieber", duration: 141, audioURL: URL(string: "https://example.com/audio5")!),
            MusicTrack(id: "6", title: "Industry Baby", artist: "Lil Nas X ft. Jack Harlow", duration: 212, audioURL: URL(string: "https://example.com/audio6")!),
            MusicTrack(id: "7", title: "Heat Waves", artist: "Glass Animals", duration: 238, audioURL: URL(string: "https://example.com/audio7")!),
            MusicTrack(id: "8", title: "As It Was", artist: "Harry Styles", duration: 167, audioURL: URL(string: "https://example.com/audio8")!),
        ]
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)
                    
                    TextField("Search music...", text: $searchText)
                        .textFieldStyle(PlainTextFieldStyle())
                    
                    if !searchText.isEmpty {
                        Button(action: {
                            searchText = ""
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.gray)
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color(.systemGray6))
                .cornerRadius(12)
                .padding(.horizontal, 20)
                .padding(.top, 20)
                
                // Category Tabs
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(MusicCategory.allCases, id: \.self) { category in
                            Button(action: {
                                selectedCategory = category
                            }) {
                                HStack(spacing: 8) {
                                    Image(systemName: category.icon)
                                        .font(.system(size: 16, weight: .medium))
                                        .foregroundColor(selectedCategory == category ? .white : .gray)
                                    
                                    Text(category.rawValue)
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundColor(selectedCategory == category ? .white : .gray)
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .background(
                                    Capsule()
                                        .fill(selectedCategory == category ? Color.blue : Color.gray.opacity(0.2))
                                )
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.top, 20)
                
                // Selected Music Display
                if let selectedMusic = selectedMusic {
                    selectedMusicView(selectedMusic)
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                }
                
                // Music List
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(filteredTracks, id: \.id) { track in
                            MusicTrackRow(
                                track: track,
                                isSelected: selectedMusic?.id == track.id,
                                isPlaying: isPlaying && currentTrack?.id == track.id,
                                onSelect: {
                                    selectedMusic = track
                                    playPreview(track)
                                },
                                onPlay: {
                                    playPreview(track)
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                }
            }
            .navigationTitle("Add Music")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .disabled(selectedMusic == nil)
                }
            }
        }
        .onDisappear {
            stopPlayback()
        }
    }
    
    private var filteredTracks: [MusicTrack] {
        if searchText.isEmpty {
            return sampleTracks
        } else {
            return sampleTracks.filter { track in
                track.title.lowercased().contains(searchText.lowercased()) ||
                track.artist.lowercased().contains(searchText.lowercased())
            }
        }
    }
    
    private func selectedMusicView(_ music: MusicTrack) -> some View {
        HStack(spacing: 12) {
            // Album Art Placeholder
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.blue.opacity(0.2))
                .frame(width: 50, height: 50)
                .overlay(
                    Image(systemName: "music.note")
                        .font(.system(size: 20))
                        .foregroundColor(.blue)
                )
            
            // Track Info
            VStack(alignment: .leading, spacing: 4) {
                Text(music.title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
                    .lineLimit(1)
                
                Text(music.artist)
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            
            Spacer()
            
            // Remove Button
            Button(action: {
                selectedMusic = nil
                stopPlayback()
            }) {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 20))
                    .foregroundColor(.gray)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.blue.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.blue, lineWidth: 1)
                )
        )
    }
    
    private func playPreview(_ track: MusicTrack) {
        // In a real app, this would play the actual audio
        // For demo purposes, we'll just update the state
        currentTrack = track
        isPlaying = true
        
        // Simulate playback stopping after 30 seconds
        DispatchQueue.main.asyncAfter(deadline: .now() + 30) {
            if currentTrack?.id == track.id {
                stopPlayback()
            }
        }
    }
    
    private func stopPlayback() {
        isPlaying = false
        currentTrack = nil
        audioPlayer?.stop()
        audioPlayer = nil
    }
}

// MARK: - Music Track Row
struct MusicTrackRow: View {
    let track: MusicTrack
    let isSelected: Bool
    let isPlaying: Bool
    let onSelect: () -> Void
    let onPlay: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            // Album Art Placeholder
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.gray.opacity(0.2))
                .frame(width: 50, height: 50)
                .overlay(
                    Image(systemName: "music.note")
                        .font(.system(size: 20))
                        .foregroundColor(.gray)
                )
            
            // Track Info
            VStack(alignment: .leading, spacing: 4) {
                Text(track.title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
                    .lineLimit(1)
                
                Text(track.artist)
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                
                Text(formatDuration(track.duration))
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Play Button
            Button(action: onPlay) {
                Image(systemName: isPlaying ? "pause.circle.fill" : "play.circle.fill")
                    .font(.system(size: 30))
                    .foregroundColor(.blue)
            }
            .buttonStyle(PlainButtonStyle())
            
            // Select Button
            Button(action: onSelect) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "plus.circle")
                    .font(.system(size: 24))
                    .foregroundColor(isSelected ? .green : .blue)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(isSelected ? Color.blue.opacity(0.1) : Color(.systemGray6))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 1)
        )
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

#if DEBUG
struct MusicSelectorView_Previews: PreviewProvider {
    static var previews: some View {
        MusicSelectorView(selectedMusic: .constant(nil))
    }
}
#endif