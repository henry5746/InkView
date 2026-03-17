import SwiftUI

struct TattooCreatorView: View {
    let bodyPart: BodyPart
    let onSelect: (TattooDesign) -> Void

    @StateObject private var dalle = DALLEService()
    @State private var description = ""
    @State private var style: TattooStyle = .traditional
    @State private var generatedImage: UIImage? = nil
    @State private var isGenerating = false
    @State private var errorMsg: String? = nil
    @State private var showAPISetup = false
    @FocusState private var inputFocused: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {

                // Context pill
                HStack(spacing: 6) {
                    Image(systemName: "mappin.circle.fill")
                        .foregroundColor(Color(hex: "9B5DE5"))
                    Text("For: \(bodyPart.displayName)")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(Color(hex: "AAAAAA"))
                }
                .padding(.horizontal, 20)

                // Style picker
                VStack(alignment: .leading, spacing: 10) {
                    label("Style")

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 9) {
                            ForEach(TattooStyle.allCases) { s in
                                Button { style = s } label: {
                                    Text(s.rawValue)
                                        .font(.system(size: 13, weight: .medium))
                                        .foregroundColor(style == s ? .white : Color(hex: "888888"))
                                        .padding(.horizontal, 14)
                                        .padding(.vertical, 8)
                                        .background(
                                            style == s ? Color(hex: "9B5DE5") : Color(hex: "1A1A1A"),
                                            in: Capsule()
                                        )
                                }
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                }

                // Description
                VStack(alignment: .leading, spacing: 10) {
                    label("Describe your tattoo")

                    ZStack(alignment: .topLeading) {
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color(hex: "141414"))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14)
                                    .stroke(inputFocused ? Color(hex: "9B5DE5") : Color(hex: "262626"), lineWidth: 1.5)
                            )

                        if description.isEmpty {
                            Text("e.g. a phoenix rising from flames, a wolf howling at the moon, geometric lotus flower…")
                                .font(.system(size: 14))
                                .foregroundColor(Color(hex: "555555"))
                                .padding(14)
                        }

                        TextEditor(text: $description)
                            .font(.system(size: 14))
                            .foregroundColor(.white)
                            .scrollContentBackground(.hidden)
                            .background(.clear)
                            .padding(10)
                            .frame(minHeight: 100)
                            .focused($inputFocused)
                    }
                    .frame(minHeight: 100)
                    .animation(.easeInOut(duration: 0.2), value: inputFocused)
                }
                .padding(.horizontal, 20)

                // Generate button
                Button { generate() } label: {
                    HStack(spacing: 10) {
                        if isGenerating {
                            ProgressView().progressViewStyle(.circular).tint(.white).scaleEffect(0.88)
                        } else {
                            Image(systemName: "wand.and.stars.inverse").font(.system(size: 17, weight: .semibold))
                        }
                        Text(isGenerating ? "Generating…" : "Generate Tattoo")
                            .font(.system(size: 16, weight: .bold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(
                        (description.trimmingCharacters(in: .whitespaces).isEmpty || isGenerating)
                            ? AnyShapeStyle(Color(hex: "333333"))
                            : AnyShapeStyle(LinearGradient(
                                colors: [Color(hex: "9B5DE5"), Color(hex: "7033C5")],
                                startPoint: .leading, endPoint: .trailing
                              )),
                        in: RoundedRectangle(cornerRadius: 14)
                    )
                }
                .disabled(description.trimmingCharacters(in: .whitespaces).isEmpty || isGenerating)
                .padding(.horizontal, 20)

                // Error banner
                if let err = errorMsg {
                    HStack(spacing: 10) {
                        Image(systemName: "exclamationmark.triangle.fill").foregroundColor(.yellow)
                        Text(err).font(.system(size: 13)).foregroundColor(.white.opacity(0.85))
                        Spacer()
                        if err.contains("API key") || err.contains("key") {
                            Button("Set Key") { showAPISetup = true }
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(Color(hex: "9B5DE5"))
                        }
                    }
                    .padding(14)
                    .background(Color.red.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
                    .padding(.horizontal, 20)
                }

                // Result
                if let img = generatedImage {
                    VStack(spacing: 14) {
                        Text("Generated Design")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 20)

                        ZStack {
                            RoundedRectangle(cornerRadius: 16).fill(Color(hex: "F0E8DC"))
                            Image(uiImage: img)
                                .resizable()
                                .scaledToFit()
                                .padding(20)
                        }
                        .aspectRatio(1, contentMode: .fit)
                        .padding(.horizontal, 20)

                        Button {
                            let design = TattooDesign(
                                name: String(description.prefix(40)),
                                category: .aiGenerated,
                                image: img,
                                isAIGenerated: true,
                                prompt: description
                            )
                            onSelect(design)
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "checkmark.circle.fill")
                                Text("Apply to Camera")
                                    .font(.system(size: 16, weight: .bold))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(
                                LinearGradient(
                                    colors: [Color(hex: "22C55E"), Color(hex: "15803D")],
                                    startPoint: .leading, endPoint: .trailing
                                ),
                                in: RoundedRectangle(cornerRadius: 14)
                            )
                        }
                        .padding(.horizontal, 20)
                    }
                }

                Spacer(minLength: 50)
            }
            .padding(.top, 8)
        }
        .sheet(isPresented: $showAPISetup) {
            APIKeySetupView()
        }
    }

    // MARK: - Helpers

    private func label(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 13, weight: .semibold))
            .foregroundColor(Color(hex: "888888"))
            .padding(.horizontal, 20)
    }

    private func generate() {
        inputFocused = false
        errorMsg = nil
        generatedImage = nil
        isGenerating = true

        Task {
            do {
                let raw = try await dalle.generateTattoo(
                    description: description.trimmingCharacters(in: .whitespaces),
                    style: style
                )
                let img = raw.removingWhiteBackground()
                await MainActor.run {
                    generatedImage = img
                    isGenerating = false
                }
            } catch {
                await MainActor.run {
                    errorMsg = error.localizedDescription
                    isGenerating = false
                }
            }
        }
    }
}
