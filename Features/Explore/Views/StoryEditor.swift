import SwiftUI
import Combine

@MainActor
class StoryEditor: ObservableObject {
    @Published var selectedTool: EditingTool = .none
    @Published var textItems: [TextItem] = []
    @Published var stickerItems: [StickerItem] = []
    @Published var drawingPaths: [DrawingPath] = []
    @Published var selectedMusic: MusicTrack?
    @Published var storyPrivacy: StoryPrivacy = .everyone
    @Published var selectedTextColor: Color = .white
    @Published var selectedTextFont: TextFont = .modern
    @Published var drawingColor: Color = .white
    @Published var drawingWidth: CGFloat = 5.0
    
    enum EditingTool {
        case none
        case text
        case sticker
        case drawing
        case music
        case filter
    }
    
    struct TextItem: Identifiable {
        let id = UUID()
        var text: String
        var position: CGPoint
        var color: Color
        var font: TextFont
        var rotation: Double
        var scale: CGFloat
        
        init(text: String, position: CGPoint, color: Color = .white, font: TextFont = .modern) {
            self.text = text
            self.position = position
            self.color = color
            self.font = font
            self.rotation = 0
            self.scale = 1.0
        }
    }
    
    struct StickerItem: Identifiable {
        let id = UUID()
        var type: StickerType
        var position: CGPoint
        var rotation: Double
        var scale: CGFloat
        
        enum StickerType {
            case emoji(String)
            case location(String)
            case mention(String)
            case hashtag(String)
            case gif(String)
            case poll(String, [String])
            case question(String)
            case music(MusicTrack)
        }
    }
    
    struct DrawingPath: Identifiable {
        let id = UUID()
        var points: [CGPoint]
        var color: Color
        var width: CGFloat
    }
    
    enum TextFont: String, CaseIterable {
        case modern = "Modern"
        case classic = "Classic"
        case typewriter = "Typewriter"
        case strong = "Strong"
        case neon = "Neon"
        
        var systemFont: Font {
            switch self {
            case .modern: return .system(size: 24, weight: .medium, design: .default)
            case .classic: return .system(size: 24, weight: .regular, design: .serif)
            case .typewriter: return .system(size: 24, weight: .medium, design: .monospaced)
            case .strong: return .system(size: 24, weight: .bold, design: .default)
            case .neon: return .system(size: 24, weight: .heavy, design: .default)
            }
        }
    }
    
    func addTextItem(_ text: String, at position: CGPoint) {
        let textItem = TextItem(text: text, position: position, color: selectedTextColor, font: selectedTextFont)
        textItems.append(textItem)
    }
    
    func addStickerItem(_ type: StickerItem.StickerType, at position: CGPoint) {
        let stickerItem = StickerItem(type: type, position: position, rotation: 0, scale: 1.0)
        stickerItems.append(stickerItem)
    }
    
    func addDrawingPath(_ points: [CGPoint]) {
        let path = DrawingPath(points: points, color: drawingColor, width: drawingWidth)
        drawingPaths.append(path)
    }
    
    func removeTextItem(_ item: TextItem) {
        textItems.removeAll { $0.id == item.id }
    }
    
    func removeStickerItem(_ item: StickerItem) {
        stickerItems.removeAll { $0.id == item.id }
    }
    
    func removeDrawingPath(_ path: DrawingPath) {
        drawingPaths.removeAll { $0.id == path.id }
    }
    
    func clearAll() {
        textItems.removeAll()
        stickerItems.removeAll()
        drawingPaths.removeAll()
        selectedMusic = nil
    }
}