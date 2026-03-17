import UIKit

enum TattooCategory: String, CaseIterable, Identifiable {
    case traditional  = "Traditional"
    case geometric    = "Geometric"
    case minimalist   = "Minimalist"
    case nature       = "Nature"
    case tribal       = "Tribal"
    case aiGenerated  = "AI Created"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .traditional: return "star.fill"
        case .geometric:   return "triangle.fill"
        case .minimalist:  return "minus"
        case .nature:      return "leaf.fill"
        case .tribal:      return "waveform"
        case .aiGenerated: return "wand.and.stars"
        }
    }
}

struct TattooDesign: Identifiable {
    let id: UUID
    let name: String
    let category: TattooCategory
    let image: UIImage
    let isAIGenerated: Bool
    let prompt: String?

    init(
        id: UUID = UUID(),
        name: String,
        category: TattooCategory,
        image: UIImage,
        isAIGenerated: Bool = false,
        prompt: String? = nil
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.image = image
        self.isAIGenerated = isAIGenerated
        self.prompt = prompt
    }
}
