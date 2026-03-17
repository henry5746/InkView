import UIKit
import Foundation

enum TattooStyle: String, CaseIterable, Identifiable {
    case traditional = "Traditional"
    case fineLine    = "Fine Line"
    case geometric   = "Geometric"
    case blackwork   = "Blackwork"
    case watercolor  = "Watercolor"

    var id: String { rawValue }
}

enum DALLEError: LocalizedError {
    case noAPIKey
    case apiError(String)
    case invalidResponse
    case invalidImageData

    var errorDescription: String? {
        switch self {
        case .noAPIKey:
            return "No API key found. Please add your OpenAI key in Settings."
        case .apiError(let msg):
            return "API Error: \(msg)"
        case .invalidResponse:
            return "Unexpected response from the server."
        case .invalidImageData:
            return "Could not decode the generated image."
        }
    }
}

class DALLEService: ObservableObject {
    @Published var isGenerating = false

    private var apiKey: String {
        UserDefaults.standard.string(forKey: "openai_api_key") ?? ""
    }

    func generateTattoo(description: String, style: TattooStyle) async throws -> UIImage {
        guard !apiKey.isEmpty else { throw DALLEError.noAPIKey }

        let prompt = buildPrompt(description: description, style: style)

        var request = URLRequest(url: URL(string: "https://api.openai.com/v1/images/generations")!)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any] = [
            "model": "dall-e-3",
            "prompt": prompt,
            "n": 1,
            "size": "1024x1024",
            "quality": "standard",
            "response_format": "b64_json"
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let errObj = json["error"] as? [String: Any],
               let msg = errObj["message"] as? String {
                throw DALLEError.apiError(msg)
            }
            throw DALLEError.invalidResponse
        }

        guard
            let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
            let arr = json["data"] as? [[String: Any]],
            let b64 = arr.first?["b64_json"] as? String,
            let imageData = Data(base64Encoded: b64),
            let image = UIImage(data: imageData)
        else {
            throw DALLEError.invalidImageData
        }

        return image
    }

    private func buildPrompt(description: String, style: TattooStyle) -> String {
        let base = "tattoo design of \(description)"
        switch style {
        case .traditional:
            return "Professional traditional black and white \(base), bold outlines, high contrast, isolated on pure white background, tattoo stencil style, clean line work, no color fills"
        case .fineLine:
            return "Fine line minimalist black and white \(base), delicate thin lines, high contrast, isolated on pure white background, modern tattoo style"
        case .geometric:
            return "Geometric black and white \(base), precise symmetrical lines, sacred geometry, isolated on pure white background, no shading"
        case .blackwork:
            return "Bold blackwork \(base), solid black fills, high contrast, isolated on pure white background, strong graphic elements, tribal influence"
        case .watercolor:
            return "Watercolor style \(base), vibrant color splashes, soft edges, artistic tattoo design, isolated on white background"
        }
    }
}
