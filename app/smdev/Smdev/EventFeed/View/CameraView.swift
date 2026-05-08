import SwiftUI
import AVFoundation
import AudioToolbox

// MARK: - QR payload models

struct QREventItem: Codable, Equatable {
    let title: String
    let date: String
    let description: String
    let address: String
    let tag: String
}

struct QREventResponse: Codable, Equatable {
    let items: QREventItem
}

// MARK: - CameraView

/// Fullscreen QR scanner for an event QR code.
/// - Scans only inside the on-screen frame (rect of interest).
/// - On success: decodes JSON into `QREventItem`, calls `onScanned`, and dismisses.
struct CameraView: View {
    @Environment(\.dismiss) private var dismiss

    let onScanned: (QREventItem) -> Void

    @State private var scanRect: CGRect = .zero
    @State private var scanLinePhase: CGFloat = 0
    @State private var lastError: String?
    @State private var showError = false

    var body: some View {
        ZStack {
            QRScannerRepresentable(
                scanRect: $scanRect,
                onCodeScanned: { code in
                    handle(code: code)
                }
            )
            .ignoresSafeArea()

            overlay

            closeButton
        }
        .alert("QR-код не распознан", isPresented: $showError) {
            Button("ОК") {}
        } message: {
            Text(lastError ?? "Неверный формат QR-кода.")
        }
    }

    private var closeButton: some View {
        VStack {
            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.white)
                        .frame(width: 44, height: 44)
                        .background(Color.black.opacity(0.45))
                        .clipShape(Circle())
                }
                .padding(.leading, 18)

                Spacer()
            }
            .padding(.top, 16)

            Spacer()
        }
    }

    private var overlay: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let frameSize = min(size.width, size.height) * 0.62
            let frameRect = CGRect(
                x: (size.width - frameSize) / 2,
                y: (size.height - frameSize) / 2,
                width: frameSize,
                height: frameSize
            )

            ZStack {
                // Dim outside the frame
                Color.black.opacity(0.55)
                    .mask(
                        Rectangle()
                            .overlay(
                                RoundedRectangle(cornerRadius: 22, style: .continuous)
                                    .frame(width: frameSize, height: frameSize)
                                    .blendMode(.destinationOut)
                            )
                            .compositingGroup()
                    )
                    .ignoresSafeArea()

                // Frame border
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .stroke(.white.opacity(0.9), lineWidth: 2)
                    .frame(width: frameSize, height: frameSize)
                    .shadow(color: .black.opacity(0.35), radius: 10, y: 6)

                // Scanner corners (like native QR scanners)
                ScannerCorners(cornerRadius: 22, cornerLength: 26)
                    .stroke(Colors.accentYellow.opacity(0.95), style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))
                    .frame(width: frameSize, height: frameSize)
                    .shadow(color: Colors.accentYellow.opacity(0.35), radius: 8, y: 4)

                // Scanning line animation (inside frame)
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(Color.clear)
                    .frame(width: frameSize, height: frameSize)
                    .overlay {
                        ScanLine()
                            .frame(width: frameSize * 0.82, height: 3)
                            .offset(y: (-frameSize / 2) + (scanLinePhase * frameSize))
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))

                VStack {
                    Spacer()
                    Text("Наведите камеру на QR-код мероприятия")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 18)
                        .padding(.vertical, 12)
                        .background(Color.black.opacity(0.5))
                        .clipShape(Capsule())
                        .padding(.bottom, 36)
                }
            }
            .onAppear {
                scanRect = frameRect
                scanLinePhase = 0
                withAnimation(.linear(duration: 1.6).repeatForever(autoreverses: false)) {
                    scanLinePhase = 1
                }
            }
            .onChange(of: size) { _ in
                scanRect = frameRect
            }
        }
    }

    private func handle(code: String) {
        guard let data = code.data(using: .utf8) else { return }

        do {
            let decoded = try JSONDecoder().decode(QREventResponse.self, from: data)
            AudioServicesPlaySystemSound(SystemSoundID(kSystemSoundID_Vibrate))
            onScanned(decoded.items)
            dismiss()
        } catch {
            // Don’t auto-close; user can try again. Show a gentle alert once.
            lastError = "Ожидался JSON вида { \"items\": { ... } }"
            showError = true
        }
    }
}

// MARK: - UIKit scanner bridge

private struct QRScannerRepresentable: UIViewControllerRepresentable {
    @Binding var scanRect: CGRect
    let onCodeScanned: (String) -> Void

    func makeUIViewController(context: Context) -> QRScannerViewController {
        let vc = QRScannerViewController()
        vc.onCodeScanned = onCodeScanned
        vc.getScanRect = { scanRect }
        return vc
    }

    func updateUIViewController(_ uiViewController: QRScannerViewController, context: Context) {
        uiViewController.getScanRect = { scanRect }
        uiViewController.updateRectOfInterestIfPossible()
    }
}

private final class QRScannerViewController: UIViewController, AVCaptureMetadataOutputObjectsDelegate {
    var onCodeScanned: ((String) -> Void)?
    var getScanRect: (() -> CGRect)?

    private let session = AVCaptureSession()
    private let metadataOutput = AVCaptureMetadataOutput()
    private var previewLayer: AVCaptureVideoPreviewLayer?
    private var hasScanned = false

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        configureSession()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer?.frame = view.bounds
        updateRectOfInterestIfPossible()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if !session.isRunning {
            DispatchQueue.global(qos: .userInitiated).async { [session] in
                session.startRunning()
            }
        }
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        if session.isRunning {
            session.stopRunning()
        }
    }

    private func configureSession() {
        guard let device = AVCaptureDevice.default(for: .video),
              let input = try? AVCaptureDeviceInput(device: device),
              session.canAddInput(input) else {
            return
        }
        session.addInput(input)

        guard session.canAddOutput(metadataOutput) else { return }
        session.addOutput(metadataOutput)
        metadataOutput.setMetadataObjectsDelegate(self, queue: .main)
        metadataOutput.metadataObjectTypes = [.qr]

        let preview = AVCaptureVideoPreviewLayer(session: session)
        preview.videoGravity = .resizeAspectFill
        preview.frame = view.bounds
        view.layer.addSublayer(preview)
        previewLayer = preview

        // Start running immediately (first appearance).
        DispatchQueue.global(qos: .userInitiated).async { [session] in
            session.startRunning()
        }
    }

    func updateRectOfInterestIfPossible() {
        guard let previewLayer, let rect = getScanRect?(), rect != .zero else { return }
        // Convert from layer coordinates to metadata coordinates.
        metadataOutput.rectOfInterest = previewLayer.metadataOutputRectConverted(fromLayerRect: rect)
    }

    func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
        guard !hasScanned,
              let obj = metadataObjects.first as? AVMetadataMachineReadableCodeObject,
              let value = obj.stringValue,
              !value.isEmpty else { return }

        hasScanned = true
        session.stopRunning()
        onCodeScanned?(value)
    }
}

// MARK: - Overlay components

/// Draws 4 corner strokes for a scanner frame.
private struct ScannerCorners: Shape {
    let cornerRadius: CGFloat
    let cornerLength: CGFloat

    func path(in rect: CGRect) -> Path {
        let r = min(cornerRadius, min(rect.width, rect.height) / 2)
        let l = max(0, min(cornerLength, min(rect.width, rect.height) / 2))

        var p = Path()

        // Top-left
        p.move(to: CGPoint(x: rect.minX + r, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.minX + l, y: rect.minY))
        p.addArc(center: CGPoint(x: rect.minX + r, y: rect.minY + r), radius: r, startAngle: .degrees(-90), endAngle: .degrees(-180), clockwise: true)
        p.addLine(to: CGPoint(x: rect.minX, y: rect.minY + l))

        // Top-right
        p.move(to: CGPoint(x: rect.maxX - r, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX - l, y: rect.minY))
        p.addArc(center: CGPoint(x: rect.maxX - r, y: rect.minY + r), radius: r, startAngle: .degrees(-90), endAngle: .degrees(0), clockwise: false)
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + l))

        // Bottom-right
        p.move(to: CGPoint(x: rect.maxX, y: rect.maxY - l))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - r))
        p.addArc(center: CGPoint(x: rect.maxX - r, y: rect.maxY - r), radius: r, startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false)
        p.addLine(to: CGPoint(x: rect.maxX - l, y: rect.maxY))

        // Bottom-left
        p.move(to: CGPoint(x: rect.minX + l, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX + r, y: rect.maxY))
        p.addArc(center: CGPoint(x: rect.minX + r, y: rect.maxY - r), radius: r, startAngle: .degrees(90), endAngle: .degrees(180), clockwise: false)
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY - l))

        return p
    }
}

private struct ScanLine: View {
    var body: some View {
        Capsule()
            .fill(
                LinearGradient(
                    colors: [
                        Colors.accentYellow.opacity(0.05),
                        Colors.accentYellow.opacity(0.95),
                        Colors.accentYellow.opacity(0.05)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .shadow(color: Colors.accentYellow.opacity(0.6), radius: 10, y: 6)
    }
}

#Preview {
    CameraView(onScanned: { _ in })
}