import SwiftUI

struct ContentView: View {
    @State private var selectedBodyPart: BodyPart? = nil

    var body: some View {
        if let bodyPart = selectedBodyPart {
            CameraContainerView(bodyPart: $selectedBodyPart, initialBodyPart: bodyPart)
                .ignoresSafeArea()
        } else {
            HomeView(selectedBodyPart: $selectedBodyPart)
        }
    }
}
