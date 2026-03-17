import SwiftUI

struct TattooGalleryView: View {
    let onSelect: (TattooDesign) -> Void

    @State private var selectedCategory: TattooCategory = .traditional

    private var galleryCategories: [TattooCategory] {
        TattooCategory.allCases.filter { $0 != .aiGenerated }
    }

    private var designs: [TattooDesign] {
        SampleTattooLibrary.designs(for: selectedCategory)
    }

    let columns = [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]

    var body: some View {
        VStack(spacing: 0) {
            // Category scroll
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(galleryCategories) { cat in
                        Button {
                            withAnimation(.spring(response: 0.28)) {
                                selectedCategory = cat
                            }
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: cat.systemImage).font(.system(size: 12))
                                Text(cat.rawValue).font(.system(size: 13, weight: .medium))
                            }
                            .foregroundColor(selectedCategory == cat ? .white : Color(hex: "888888"))
                            .padding(.horizontal, 13)
                            .padding(.vertical, 8)
                            .background(
                                selectedCategory == cat ? Color(hex: "9B5DE5") : Color(hex: "1A1A1A"),
                                in: Capsule()
                            )
                        }
                    }
                }
                .padding(.horizontal, 18)
            }
            .padding(.bottom, 14)

            // Tattoo grid
            ScrollView {
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(designs) { design in
                        TattooThumbnail(design: design)
                            .onTapGesture { onSelect(design) }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 40)
            }
        }
    }
}

struct TattooThumbnail: View {
    let design: TattooDesign

    var body: some View {
        ZStack {
            // Skin-tone background so black tattoos are visible
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(hex: "F0E8DC"))
                .aspectRatio(1, contentMode: .fit)

            Image(uiImage: design.image)
                .resizable()
                .scaledToFit()
                .padding(10)

            VStack {
                Spacer()
                Text(design.name)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(Color(hex: "333333"))
                    .lineLimit(1)
                    .padding(.horizontal, 6)
                    .padding(.bottom, 6)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color(hex: "2A2A2A"), lineWidth: 1)
        )
    }
}
