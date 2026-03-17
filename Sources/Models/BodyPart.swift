import Foundation
import CoreGraphics

enum BodyPart: String, CaseIterable, Identifiable {
    case forearm    = "forearm"
    case upperArm   = "upper_arm"
    case bicep      = "bicep"
    case shoulder   = "shoulder"
    case chest      = "chest"
    case abs        = "abs"
    case stomach    = "stomach"
    case neck       = "neck"
    case wrist      = "wrist"
    case ankle      = "ankle"
    case back       = "back"
    case calf       = "calf"
    case thigh      = "thigh"
    case hand       = "hand"
    case spine      = "spine"
    case ribcage    = "ribcage"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .forearm:  return "Forearm"
        case .upperArm: return "Upper Arm"
        case .bicep:    return "Bicep"
        case .shoulder: return "Shoulder"
        case .chest:    return "Chest"
        case .abs:      return "Abs"
        case .stomach:  return "Stomach"
        case .neck:     return "Neck"
        case .wrist:    return "Wrist"
        case .ankle:    return "Ankle"
        case .back:     return "Back"
        case .calf:     return "Calf"
        case .thigh:    return "Thigh"
        case .hand:     return "Hand"
        case .spine:    return "Spine"
        case .ribcage:  return "Rib Cage"
        }
    }

    var systemImage: String {
        switch self {
        case .forearm:  return "hand.raised"
        case .upperArm: return "figure.arms.open"
        case .bicep:    return "figure.strengthtraining.traditional"
        case .shoulder: return "figure.stand"
        case .chest:    return "heart.fill"
        case .abs:      return "figure.core.training"
        case .stomach:  return "circle.dashed"
        case .neck:     return "person.fill"
        case .wrist:    return "applewatch"
        case .ankle:    return "figure.walk"
        case .back:     return "figure.mind.and.body"
        case .calf:     return "figure.run"
        case .thigh:    return "figure.step.training"
        case .hand:     return "hand.raised.fill"
        case .spine:    return "rectangle.split.3x1.fill"
        case .ribcage:  return "waveform.path.ecg"
        }
    }

    /// Normalized position (0–1) for the tattoo overlay's starting center
    var defaultNormalizedPosition: CGPoint {
        switch self {
        case .forearm:  return CGPoint(x: 0.5, y: 0.72)
        case .upperArm: return CGPoint(x: 0.5, y: 0.44)
        case .bicep:    return CGPoint(x: 0.5, y: 0.40)
        case .shoulder: return CGPoint(x: 0.5, y: 0.30)
        case .chest:    return CGPoint(x: 0.5, y: 0.35)
        case .abs:      return CGPoint(x: 0.5, y: 0.55)
        case .stomach:  return CGPoint(x: 0.5, y: 0.60)
        case .neck:     return CGPoint(x: 0.5, y: 0.22)
        case .wrist:    return CGPoint(x: 0.5, y: 0.80)
        case .ankle:    return CGPoint(x: 0.5, y: 0.87)
        case .back:     return CGPoint(x: 0.5, y: 0.40)
        case .calf:     return CGPoint(x: 0.5, y: 0.74)
        case .thigh:    return CGPoint(x: 0.5, y: 0.62)
        case .hand:     return CGPoint(x: 0.5, y: 0.78)
        case .spine:    return CGPoint(x: 0.5, y: 0.48)
        case .ribcage:  return CGPoint(x: 0.5, y: 0.45)
        }
    }

    /// Default overlay size in points
    var defaultSize: CGFloat {
        switch self {
        case .forearm:  return 115
        case .upperArm: return 110
        case .bicep:    return 100
        case .shoulder: return 105
        case .chest:    return 145
        case .abs:      return 135
        case .stomach:  return 125
        case .neck:     return 75
        case .wrist:    return 70
        case .ankle:    return 70
        case .back:     return 165
        case .calf:     return 100
        case .thigh:    return 130
        case .hand:     return 90
        case .spine:    return 185
        case .ribcage:  return 140
        }
    }

    func defaultPosition(in size: CGSize) -> CGPoint {
        CGPoint(
            x: defaultNormalizedPosition.x * size.width,
            y: defaultNormalizedPosition.y * size.height
        )
    }
}
