//  CameraView.swift
//  mrkd

import SwiftUI
import AVFoundation
import Photos
import Combine

struct CameraView: View {

    @Binding var imageData: Data?
    @Environment(\.dismiss) private var dismiss
    @StateObject private var camera = CameraModel()

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            CameraPreviewView(session: camera.session)
                .ignoresSafeArea()

            VStack {
                HStack {
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 18))
                            .foregroundStyle(.white)
                            .frame(width: 44, height: 44)
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 12)

                Spacer()

                HStack(spacing: 20) {
                    if camera.hasUltraWide {
                        Button {
                            camera.switchLens(.ultraWide)
                        } label: {
                            Text("0.5x")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(camera.currentLens == .ultraWide ? .yellow : .white)
                                .frame(width: 44, height: 44)
                                .background(camera.currentLens == .ultraWide ? Color.white.opacity(0.25) : Color.white.opacity(0.12))
                                .clipShape(Circle())
                        }
                        .buttonStyle(.plain)
                    }

                    Button {
                        camera.switchLens(.wide)
                    } label: {
                        Text("1x")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(camera.currentLens == .wide ? .yellow : .white)
                            .frame(width: 44, height: 44)
                            .background(camera.currentLens == .wide ? Color.white.opacity(0.25) : Color.white.opacity(0.12))
                            .clipShape(Circle())
                    }
                    .buttonStyle(.plain)
                }
                .padding(.bottom, 16)

                Button {
                    camera.capture { image in
                        imageData = image.jpegData(compressionQuality: 0.8)
                        CameraView.saveToMrkdAlbum(image)
                        dismiss()
                    }
                } label: {
                    Circle()
                        .stroke(.white, lineWidth: 4)
                        .frame(width: 72, height: 72)
                        .overlay(
                            Circle()
                                .fill(.white)
                                .frame(width: 60, height: 60)
                        )
                }
                .buttonStyle(.plain)
                .padding(.bottom, 40)
            }
        }
        .persistentSystemOverlays(.hidden)
        .onAppear { camera.start() }
        .onDisappear { camera.stop() }
    }

    static func saveToMrkdAlbum(_ image: UIImage) {
        func album() -> PHAssetCollection? {
            let opts = PHFetchOptions()
            opts.predicate = NSPredicate(format: "title = %@", "mrkd")
            if let existing = PHAssetCollection.fetchAssetCollections(with: .album, subtype: .any, options: opts).firstObject {
                return existing
            }
            var placeholder: PHObjectPlaceholder?
            try? PHPhotoLibrary.shared().performChangesAndWait {
                placeholder = PHAssetCollectionChangeRequest.creationRequestForAssetCollection(withTitle: "mrkd").placeholderForCreatedAssetCollection
            }
            guard let id = placeholder?.localIdentifier else { return nil }
            return PHAssetCollection.fetchAssetCollections(withLocalIdentifiers: [id], options: nil).firstObject
        }

        guard let collection = album() else { return }
        PHPhotoLibrary.shared().performChanges {
            let request = PHAssetChangeRequest.creationRequestForAsset(from: image)
            guard let placeholder = request.placeholderForCreatedAsset else { return }
            let albumRequest = PHAssetCollectionChangeRequest(for: collection)
            albumRequest?.addAssets([placeholder] as NSArray)
        }
    }
}

enum LensType {
    case ultraWide
    case wide
}

class CameraModel: NSObject, ObservableObject, AVCapturePhotoCaptureDelegate {

    let session = AVCaptureSession()
    private let output = AVCapturePhotoOutput()
    private var currentInput: AVCaptureDeviceInput?
    private var completion: ((UIImage) -> Void)?

    @Published var currentLens: LensType = .wide
    @Published var hasUltraWide = false

    override init() {
        super.init()
        hasUltraWide = AVCaptureDevice.default(.builtInUltraWideCamera, for: .video, position: .back) != nil
    }

    func start() {
        guard !session.isRunning else { return }
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        switch status {
        case .authorized:
            configure()
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { [weak self] granted in
                if granted { DispatchQueue.main.async { self?.configure() } }
            }
        default:
            break
        }
    }

    private func configure() {
        DispatchQueue.global(qos: .userInitiated).async {
            self.session.sessionPreset = .photo
            self.switchLens(.wide)
            self.session.startRunning()
        }
    }

    func stop() {
        session.stopRunning()
    }

    func switchLens(_ lens: LensType) {
        let device: AVCaptureDevice?
        switch lens {
        case .ultraWide:
            device = AVCaptureDevice.default(.builtInUltraWideCamera, for: .video, position: .back)
        case .wide:
            device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back)
        }

        guard let device, let newInput = try? AVCaptureDeviceInput(device: device) else { return }

        session.beginConfiguration()
        if let currentInput { session.removeInput(currentInput) }
        if session.canAddInput(newInput) {
            session.addInput(newInput)
            currentInput = newInput
        }
        if !session.outputs.contains(output), session.canAddOutput(output) {
            session.addOutput(output)
        }
        session.commitConfiguration()

        DispatchQueue.main.async { self.currentLens = lens }
    }

    func capture(completion: @escaping (UIImage) -> Void) {
        self.completion = completion
        let settings = AVCapturePhotoSettings()
        output.capturePhoto(with: settings, delegate: self)
    }

    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        guard let data = photo.fileDataRepresentation(), let image = UIImage(data: data) else { return }
        DispatchQueue.main.async { self.completion?(image) }
    }
}

struct CameraPreviewView: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> PreviewUIView {
        let view = PreviewUIView()
        view.previewLayer.session = session
        return view
    }

    func updateUIView(_ uiView: PreviewUIView, context: Context) {}

    class PreviewUIView: UIView {
        let previewLayer = AVCaptureVideoPreviewLayer()

        override init(frame: CGRect) {
            super.init(frame: frame)
            previewLayer.videoGravity = .resizeAspectFill
            layer.addSublayer(previewLayer)
        }

        required init?(coder: NSCoder) { fatalError() }

        override func layoutSubviews() {
            super.layoutSubviews()
            previewLayer.frame = bounds
        }
    }
}
