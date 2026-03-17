import SwiftUI

struct APIKeySetupView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var apiKey = UserDefaults.standard.string(forKey: "openai_api_key") ?? ""
    @State private var saved = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "080808").ignoresSafeArea()

                VStack(spacing: 0) {
                    // Icon + title
                    VStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(Color(hex: "9B5DE5").opacity(0.15))
                                .frame(width: 80, height: 80)
                            Image(systemName: "key.fill")
                                .font(.system(size: 34))
                                .foregroundColor(Color(hex: "9B5DE5"))
                        }
                        .padding(.top, 30)

                        Text("OpenAI API Key")
                            .font(.system(size: 22, weight: .bold))
                            .foregroundColor(.white)

                        Text("Required to generate tattoos with AI.\nYour key is stored only on this device.")
                            .font(.system(size: 14))
                            .foregroundColor(Color(hex: "888888"))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 30)
                    }

                    Spacer().frame(height: 36)

                    // Input
                    VStack(alignment: .leading, spacing: 8) {
                        Text("API Key")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(Color(hex: "888888"))
                            .padding(.horizontal, 24)

                        SecureField("sk-...", text: $apiKey)
                            .font(.system(size: 14))
                            .foregroundColor(.white)
                            .padding(14)
                            .background(Color(hex: "141414"), in: RoundedRectangle(cornerRadius: 12))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color(hex: "2A2A2A"), lineWidth: 1)
                            )
                            .padding(.horizontal, 24)
                    }

                    Spacer().frame(height: 20)

                    // Save
                    Button {
                        UserDefaults.standard.set(apiKey.trimmingCharacters(in: .whitespaces), forKey: "openai_api_key")
                        withAnimation { saved = true }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { dismiss() }
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: saved ? "checkmark.circle.fill" : "square.and.arrow.down")
                            Text(saved ? "Saved!" : "Save API Key")
                                .font(.system(size: 16, weight: .bold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(
                            saved ? Color.green : Color(hex: "9B5DE5"),
                            in: RoundedRectangle(cornerRadius: 14)
                        )
                    }
                    .padding(.horizontal, 24)
                    .disabled(apiKey.trimmingCharacters(in: .whitespaces).isEmpty)
                    .opacity(apiKey.trimmingCharacters(in: .whitespaces).isEmpty ? 0.5 : 1)

                    Spacer().frame(height: 18)

                    Link("Get a key at platform.openai.com →",
                         destination: URL(string: "https://platform.openai.com/api-keys")!)
                        .font(.system(size: 13))
                        .foregroundColor(Color(hex: "9B5DE5"))

                    Spacer()
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }.foregroundColor(.gray)
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
