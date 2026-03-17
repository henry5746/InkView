import SwiftUI

struct DesignPickerView: View {
    let bodyPart: BodyPart
    let onSelect: (TattooDesign) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var tab = 0   // 0 = Gallery, 1 = AI Create

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "080808").ignoresSafeArea()

                VStack(spacing: 0) {
                    // Tab switcher
                    tabSwitcher
                        .padding(.horizontal, 20)
                        .padding(.top, 12)
                        .padding(.bottom, 16)

                    if tab == 0 {
                        TattooGalleryView(onSelect: onSelect)
                    } else {
                        TattooCreatorView(bodyPart: bodyPart, onSelect: onSelect)
                    }
                }
            }
            .navigationTitle("Choose a Design")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundColor(Color(hex: "9B5DE5"))
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private var tabSwitcher: some View {
        HStack(spacing: 0) {
            ForEach(["Gallery", "AI Create"], id: \.self) { label in
                let active = (label == "Gallery") ? (tab == 0) : (tab == 1)
                Button {
                    withAnimation(.spring(response: 0.28)) {
                        tab = (label == "Gallery") ? 0 : 1
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: label == "Gallery" ? "photo.stack" : "wand.and.stars")
                            .font(.system(size: 13))
                        Text(label).font(.system(size: 15, weight: .semibold))
                    }
                    .foregroundColor(active ? .white : Color(hex: "666666"))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(active ? Color(hex: "9B5DE5") : Color.clear, in: RoundedRectangle(cornerRadius: 10))
                }
            }
        }
        .padding(5)
        .background(Color(hex: "1A1A1A"), in: RoundedRectangle(cornerRadius: 14))
    }
}
