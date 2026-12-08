import Foundation
import SwiftUI

enum MiniAppType: String, CaseIterable, Identifiable {
    case browser = "المتصفح"
    case youtube = "يوتيوب"
    case notes = "الملاحظات"
    case calculator = "الحاسبة"
    
    var id: String { rawValue }
    
    var icon: String {
        switch self {
        case .browser: return "safari.fill"
        case .youtube: return "play.rectangle.fill"
        case .notes: return "note.text"
        case .calculator: return "plus.forwardslash.minus"
        }
    }
    
    var color: Color {
        switch self {
        case .browser: return .blue
        case .youtube: return .red
        case .notes: return .yellow
        case .calculator: return .orange
        }
    }
    
    var defaultURL: String {
        switch self {
        case .browser: return "https://www.google.com"
        case .youtube: return "https://m.youtube.com"
        default: return ""
        }
    }
}

struct FloatingWindowItem: Identifiable {
    let id = UUID()
    let type: MiniAppType
    var offset: CGSize = .zero
    var scale: CGFloat = 1.0
    var urlString: String
    
    init(type: MiniAppType) {
        self.type = type
        self.urlString = type.defaultURL
    }
}
