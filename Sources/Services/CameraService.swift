import AVFoundation
import UIKit

class CameraService: NSObject, ObservableObject {
    @Published var isRunning = false
    @Published var error: String? = nil

    let session = AVCaptureSession()
    private let photoOutput = AVCapturePhotoOutput()
    private var currentPosition: AVCaptureDevice.Position = .back
    private var pendingDelegate: PhotoDelegate? = nil

    override init() {
        super.init()
    }

    func configure() {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            setupSession()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                if granted {
                    DispatchQueue.main.async { self?.setupSession() }
                } else {
                    DispatchQueue.main.async { self?.error = "Camera access denied." }
                }
            }
        default:
            error = "Camera access denied. Please enable it in Settings."
        }
    }

    var isSimulator: Bool {
        #if targetEnvironment(simulator)
        return true
        #else
        return false
        #endif
    }

    private func setupSession() {
        // iOS Simulator has no camera hardware — skip silently
        guard !isSimulator else {
            DispatchQueue.main.async { self.isRunning = true }
            return
        }

        session.beginConfiguration()
        session.sessionPreset = .photo

        // Remove existing I/O
        session.inputs.forEach { session.removeInput($0) }
        session.outputs.forEach { session.removeOutput($0) }

        // On Mac (Designed for iPhone), pick any available video device
        let device: AVCaptureDevice?
        #if targetEnvironment(macCatalyst)
        device = AVCaptureDevice.default(for: .video)
        #else
        device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: currentPosition)
        #endif

        guard
            let device,
            let input = try? AVCaptureDeviceInput(device: device),
            session.canAddInput(input)
        else {
            session.commitConfiguration()
            return
        }
        session.addInput(input)

        if session.canAddOutput(photoOutput) {
            session.addOutput(photoOutput)
        }

        session.commitConfiguration()

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            self?.session.startRunning()
            DispatchQueue.main.async { self?.isRunning = true }
        }
    }

    func flipCamera() {
        currentPosition = (currentPosition == .back) ? .front : .back
        setupSession()
    }

    func capturePhoto(completion: @escaping (UIImage?) -> Void) {
        guard isRunning else { completion(nil); return }
        let settings = AVCapturePhotoSettings()
        let delegate = PhotoDelegate(completion: { [weak self] image in
            completion(image)
            self?.pendingDelegate = nil
        })
        pendingDelegate = delegate
        photoOutput.capturePhoto(with: settings, delegate: delegate)
    }

    func stop() {
        session.stopRunning()
        isRunning = false
    }
}

private class PhotoDelegate: NSObject, AVCapturePhotoCaptureDelegate {
    let completion: (UIImage?) -> Void

    init(completion: @escaping (UIImage?) -> Void) {
        self.completion = completion
    }

    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        guard let data = photo.fileDataRepresentation(),
              let image = UIImage(data: data) else {
            completion(nil)
            return
        }
        completion(image)
    }
}
