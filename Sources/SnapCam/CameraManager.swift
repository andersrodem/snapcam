import AVFoundation
import AppKit

enum CameraError: LocalizedError {
    case noDevice
    case notAuthorized
    case sessionNotRunning
    case captureInProgress
    case noImageData

    var errorDescription: String? {
        switch self {
        case .noDevice: return "No Continuity Camera found — is your iPhone nearby?"
        case .notAuthorized: return "Camera access denied — grant in System Settings > Privacy > Camera"
        case .sessionNotRunning: return "Camera session not running"
        case .captureInProgress: return "A capture is already in progress"
        case .noImageData: return "No image data received"
        }
    }
}

class CameraManager: NSObject, ObservableObject {
    let captureSession = AVCaptureSession()
    private let photoOutput = AVCapturePhotoOutput()
    private let sessionQueue = DispatchQueue(label: "com.snapcam.session")

    /// iPhone is nearby and visible to the system
    @Published var isDeviceAvailable = false
    /// Capture session is actively running (camera in use)
    @Published var isSessionRunning = false
    /// User has chosen to connect
    @Published var isConnected = false
    @Published var deviceName: String?
    @Published var lastResult: SnapResult?
    @Published var snappedImage: NSImage?

    enum SnapResult: Equatable {
        case success(Int)
        case failure(String)
    }

    private var captureCompletion: ((Result<Data, Error>) -> Void)?
    private var currentDevice: AVCaptureDevice?
    private var devicesObservation: NSKeyValueObservation?
    private var discoverySession: AVCaptureDevice.DiscoverySession!

    var iPhoneCamera: AVCaptureDevice? {
        discoverySession?.devices.first { $0.isContinuityCamera }
    }

    // MARK: - Discovery

    func startDiscovery() {
        discoverySession = AVCaptureDevice.DiscoverySession(
            deviceTypes: [.external],
            mediaType: .video,
            position: .unspecified
        )

        devicesObservation = discoverySession.observe(
            \.devices, options: [.new, .initial]
        ) { [weak self] _, _ in
            self?.handleDeviceListChanged()
        }

        AVCaptureDevice.requestAccess(for: .video) { _ in }
    }

    private func handleDeviceListChanged() {
        let camera = iPhoneCamera
        DispatchQueue.main.async { [weak self] in
            self?.isDeviceAvailable = camera != nil
            self?.deviceName = camera?.localizedName
        }

        // If device disappeared while connected, tear down
        if camera == nil, currentDevice != nil {
            sessionQueue.async { [weak self] in
                self?.teardownSession()
            }
            DispatchQueue.main.async { [weak self] in
                self?.isConnected = false
            }
        }
    }

    // MARK: - Connect / Disconnect

    func connect() {
        guard let device = iPhoneCamera else { return }
        isConnected = true
        sessionQueue.async { [weak self] in
            self?.setupSession(device: device)
        }
    }

    func disconnect() {
        isConnected = false
        sessionQueue.async { [weak self] in
            self?.teardownSession()
        }
    }

    // MARK: - Session

    private func setupSession(device: AVCaptureDevice) {
        guard AVCaptureDevice.authorizationStatus(for: .video) == .authorized else { return }

        captureSession.beginConfiguration()
        captureSession.sessionPreset = .photo

        for input in captureSession.inputs { captureSession.removeInput(input) }

        let input: AVCaptureDeviceInput
        do {
            input = try AVCaptureDeviceInput(device: device)
        } catch {
            captureSession.commitConfiguration()
            return
        }

        guard captureSession.canAddInput(input) else {
            captureSession.commitConfiguration()
            return
        }
        captureSession.addInput(input)

        if captureSession.outputs.isEmpty {
            guard captureSession.canAddOutput(photoOutput) else {
                captureSession.commitConfiguration()
                return
            }
            captureSession.addOutput(photoOutput)
        }

        captureSession.commitConfiguration()
        captureSession.startRunning()
        currentDevice = device

        DispatchQueue.main.async { [weak self] in
            self?.isSessionRunning = true
        }
    }

    private func teardownSession() {
        captureSession.stopRunning()
        currentDevice = nil

        DispatchQueue.main.async { [weak self] in
            self?.isSessionRunning = false
        }
    }

    // MARK: - Capture

    func capturePhoto(completion: @escaping (Result<Data, Error>) -> Void) {
        sessionQueue.async { [weak self] in
            guard let self else { return }

            guard AVCaptureDevice.authorizationStatus(for: .video) == .authorized else {
                completion(.failure(CameraError.notAuthorized))
                return
            }

            guard self.iPhoneCamera != nil else {
                completion(.failure(CameraError.noDevice))
                return
            }

            guard self.captureCompletion == nil else {
                completion(.failure(CameraError.captureInProgress))
                return
            }

            guard self.captureSession.isRunning else {
                completion(.failure(CameraError.sessionNotRunning))
                return
            }

            self.captureCompletion = completion

            let settings = AVCapturePhotoSettings()
            settings.flashMode = .off
            self.photoOutput.capturePhoto(with: settings, delegate: self)
        }
    }

    func snapAndCopy() {
        capturePhoto { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                switch result {
                case .success(let data):
                    if let compressed = ImageCompressor.compress(data) {
                        ClipboardManager.copy(compressed)
                        self.snappedImage = NSImage(data: compressed)
                        self.lastResult = .success(compressed.count)
                        NSSound(named: "Tink")?.play()
                    } else {
                        self.lastResult = .failure("Compression failed")
                        NSSound(named: "Basso")?.play()
                    }
                case .failure(let error):
                    self.lastResult = .failure(error.localizedDescription)
                    NSSound(named: "Basso")?.play()
                }
            }
        }
    }

    deinit {
        devicesObservation?.invalidate()
    }
}

extension CameraManager: AVCapturePhotoCaptureDelegate {
    func photoOutput(
        _ output: AVCapturePhotoOutput,
        didFinishProcessingPhoto photo: AVCapturePhoto,
        error: Error?
    ) {
        let completion = captureCompletion
        captureCompletion = nil

        if let error {
            completion?(.failure(error))
            return
        }

        guard let data = photo.fileDataRepresentation() else {
            completion?(.failure(CameraError.noImageData))
            return
        }

        completion?(.success(data))
    }
}
