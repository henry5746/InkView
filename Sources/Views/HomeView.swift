import SwiftUI

struct HomeView: View {
    @Binding var selectedBodyPart: BodyPart?
    @State private var showSettings = false

    let columns = [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                HStack {
                    Spacer()
                    Button { showSettings = true } label: {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.gray)
                            .padding()
                    }
                }

                VStack(spacing: 6) {
                    Text("INKVIEW")
                        .font(.system(size: 38, weight: .black))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.white, Color(hex: "9B5DE5")],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                    Text("Where do you want your tattoo?")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundColor(Color(hex: "888888"))
                }
                .padding(.bottom, 28)

                ScrollView {
                    LazyVGrid(columns: columns, spacing: 14) {
                        ForEach(BodyPart.allCases) { part in
                            BodyPartCard(bodyPart: part) {
                                selectedBodyPart = part
                            }
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.bottom, 40)
                }
            }
        }
        .sheet(isPresented: $showSettings) {
            APIKeySetupView()
        }
    }
}

// MARK: - Body Part Card

struct BodyPartCard: View {
    let bodyPart: BodyPart
    let action: () -> Void
    @State private var pressed = false

    var body: some View {
        Button(action: action) {
            VStack(spacing: 9) {
                Image(systemName: bodyPart.systemImage)
                    .font(.system(size: 26))
                    .foregroundColor(Color(hex: "9B5DE5"))
                Text(bodyPart.displayName)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
            }
            .padding(.vertical, 18)
            .frame(maxWidth: .infinity)
            .background(Color(hex: "141414"), in: RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color(hex: "262626"), lineWidth: 1)
            )
        }
        .buttonStyle(PressedButtonStyle())
    }
}

struct PressedButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.93 : 1.0)
            .animation(.spring(response: 0.2, dampingFraction: 0.7), value: configuration.isPressed)
    }
}
