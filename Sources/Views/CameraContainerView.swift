import SwiftUI
import AVFoundation
import Photos

struct CameraContainerView: View {
    @Binding var bodyPart: BodyPart?
    let initialBodyPart: BodyPart

    @StateObject private var camera = CameraService()

    // Tattoo overlay state
    @State private var selectedDesign: TattooDesign? = nil
    @State private var overlayPosition: CGPoint = .zero
    @State private var overlaySize: CGFloat = 120
    @State private var overlayRotation: Angle = .zero

    // Live gesture deltas
    @State private var dragOffset: CGSize = .zero
    @State private var scaleMultiplier: CGFloat = 1.0
    @State private var rotationDelta: Angle = .zero

    // UI state
    @State private var showDesignPicker = false
    @State private var showSaved = false
    @State private var savedSuccess = false
    @State private var isEditing = false

    // Use UIScreen for reliable screen dimensions
    private var screenW: CGFloat { UIScreen.main.bounds.width }
    private var screenH: CGFloat { UIScreen.main.bounds.height }

    var body: some View {
        ZStack {
            // ── 1. Camera preview — explicit full-screen frame ──
            #if targetEnvironment(simulator)
            // Simulator has no camera: show a stand-in background
            ZStack {
                Color(hex: "1A1A2E")
                VStack(spacing: 12) {
                    Image(systemName: "camera.slash.fill")
                        .font(.system(size: 48))
                        .foregroundColor(.white.opacity(0.3))
                    Text("Camera unavailable in Simulator")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.4))
                    Text("Run on Mac (Designed for iPhone)\nor a real device to see the camera")
                        .font(.system(size: 12))
                        .foregroundColor(.white.opacity(0.25))
                        .multilineTextAlignment(.center)
                }
            }
            .frame(width: screenW, height: screenH)
            .ignoresSafeArea()
            #else
            CameraPreviewView(session: camera.session)
                .frame(width: screenW, height: screenH)
                .ignoresSafeArea()
            #endif

            // ── 2. Tattoo overlay ────────────────────────────────
            if let design = selectedDesign {
                Image(uiImage: design.image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: max(50, overlaySize * scaleMultiplier))
                    .rotationEffect(overlayRotation + rotationDelta)
                    .overlay(
                        RoundedRectangle(cornerRadius: 4)
                            .stroke(Color.white.opacity(isEditing ? 0.6 : 0), lineWidth: 1.5)
                            .frame(
                                width:  max(50, overlaySize * scaleMultiplier) + 20,
                                height: max(50, overlaySize * scaleMultiplier) + 20
                            )
                    )
                    .position(
                        x: overlayPosition.x + dragOffset.width,
                        y: overlayPosition.y + dragOffset.height
                    )
                    .gesture(
                        SimultaneousGesture(
                            DragGesture(minimumDistance: 2)
                                .onChanged { v in
                                    dragOffset = v.translation
                                    startEditing()
                                }
                                .onEnded { v in
                                    overlayPosition.x += v.translation.width
                                    overlayPosition.y += v.translation.height
                                    dragOffset = .zero
                                },
                            SimultaneousGesture(
                                MagnificationGesture()
                                    .onChanged { v in
                                        scaleMultiplier = v
                                        startEditing()
                                    }
                                    .onEnded { v in
                                        overlaySize = max(50, min(500, overlaySize * v))
                                        scaleMultiplier = 1.0
                                    },
                                RotationGesture()
                                    .onChanged { v in
                                        rotationDelta = v
                                        startEditing()
                                    }
                                    .onEnded { v in
                                        overlayRotation += v
                                        rotationDelta = .zero
                                    }
                            )
                        )
                    )
            }

            // ── 3. UI controls ───────────────────────────────────
            VStack(spacing: 0) {
                topBar
                Spacer()
                hint(selectedDesign == nil
                     ? "Tap Design to choose or create a tattoo"
                     : "Drag  ·  Pinch to resize  ·  Twist to rotate")
                bottomBar
            }
            .frame(width: screenW, height: screenH)

            // ── 4. Save toast ────────────────────────────────────
            if showSaved {
                VStack {
                    Spacer()
                    HStack(spacing: 8) {
                        Image(systemName: savedSuccess ? "checkmark.circle.fill" : "xmark.circle.fill")
                        Text(savedSuccess ? "Saved to Photos" : "Could not save")
                    }
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 22).padding(.vertical, 12)
                    .background(savedSuccess ? Color.green.opacity(0.9) : Color.red.opacity(0.9), in: Capsule())
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .padding(.bottom, 150)
                }
            }
        }
        .ignoresSafeArea()
        .onAppear {
            camera.configure()
            placeOverlayAtDefault()
        }
        .sheet(isPresented: $showDesignPicker) {
            DesignPickerView(bodyPart: initialBodyPart) { design in
                selectedDesign = design
                showDesignPicker = false
                placeOverlayAtDefault()
            }
        }
    }

    // MARK: - Sub-views

    private var topBar: some View {
        HStack {
            Button { bodyPart = nil } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(.ultraThinMaterial, in: Circle())
            }

            Spacer()

            Text(initialBodyPart.displayName.uppercased())
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .foregroundColor(.white)
                .padding(.horizontal, 14).padding(.vertical, 7)
                .background(.ultraThinMaterial, in: Capsule())

            Spacer()

            Button { camera.flipCamera() } label: {
                Image(systemName: "camera.rotate.fill")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(.ultraThinMaterial, in: Circle())
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 56)
    }

    private func hint(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 12, weight: .medium))
            .foregroundColor(.white.opacity(0.8))
            .padding(.horizontal, 16).padding(.vertical, 8)
            .background(.black.opacity(0.5), in: Capsule())
            .padding(.bottom, 12)
    }

    private var bottomBar: some View {
        HStack(spacing: 26) {
            squareButton(icon: "wand.and.stars", label: "Design") {
                showDesignPicker = true
            }

            // Shutter
            Button { capture() } label: {
                ZStack {
                    Circle().fill(.white).frame(width: 70, height: 70)
                    Circle().stroke(.white.opacity(0.35), lineWidth: 4).frame(width: 84, height: 84)
                }
            }

            squareButton(icon: "arrow.counterclockwise", label: "Reset") {
                withAnimation(.spring(response: 0.3)) { placeOverlayAtDefault() }
            }
            .opacity(selectedDesign != nil ? 1 : 0.3)
            .disabled(selectedDesign == nil)
        }
        .padding(.bottom, 48)
    }

    private func squareButton(icon: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 5) {
                Image(systemName: icon).font(.system(size: 21))
                Text(label).font(.system(size: 11, weight: .medium))
            }
            .foregroundColor(.white)
            .frame(width: 68, height: 68)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
        }
    }

    // MARK: - Helpers

    private func placeOverlayAtDefault() {
        let size = CGSize(width: screenW, height: screenH)
        overlayPosition  = initialBodyPart.defaultPosition(in: size)
        overlaySize      = initialBodyPart.defaultSize
        overlayRotation  = .zero
        dragOffset       = .zero
        scaleMultiplier  = 1.0
        rotationDelta    = .zero
    }

    private func startEditing() {
        isEditing = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            withAnimation { isEditing = false }
        }
    }

    private func capture() {
        camera.capturePhoto { photo in
            guard let photo else { return }
            let screenSize = CGSize(width: screenW, height: screenH)
            let result: UIImage
            if let design = selectedDesign {
                result = photo.compositingTattoo(
                    design: design.image,
                    position: overlayPosition,
                    size: overlaySize,
                    rotation: overlayRotation,
                    screenSize: screenSize
                )
            } else {
                result = photo
            }
            saveToPhotos(result)
        }
    }

    private func saveToPhotos(_ image: UIImage) {
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
            guard status == .authorized || status == .limited else {
                DispatchQueue.main.async { toast(success: false) }
                return
            }
            PHPhotoLibrary.shared().performChanges({
                PHAssetChangeRequest.creationRequestForAsset(from: image)
            }) { ok, _ in
                DispatchQueue.main.async { toast(success: ok) }
            }
        }
    }

    private func toast(success: Bool) {
        savedSuccess = success
        withAnimation(.spring()) { showSaved = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            withAnimation { showSaved = false }
        }
    }
}

// MARK: - AVFoundation Camera Preview

struct CameraPreviewView: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> PreviewUIView {
        let v = PreviewUIView()
        v.session = session
        v.backgroundColor = .black
        return v
    }

    func updateUIView(_ uiView: PreviewUIView, context: Context) {
        // keep layer gravity correct after any update
        uiView.previewLayer.videoGravity = .resizeAspectFill
    }
}

final class PreviewUIView: UIView {
    override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }

    var previewLayer: AVCaptureVideoPreviewLayer {
        layer as! AVCaptureVideoPreviewLayer
    }

    var session: AVCaptureSession? {
        get { previewLayer.session }
        set {
            previewLayer.session = newValue
            previewLayer.videoGravity = .resizeAspectFill
        }
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        previewLayer.frame = bounds
    }
}
