import SwiftUI
import UIKit

struct ContentView: View {
    @State private var kind: QRKind = .url
    @State private var input = QRInput()
    @State private var color: Color = .black
    @State private var savedMessage: String?

    private var payload: String? { QRPayload.make(kind, input) }

    private var qrImage: UIImage? {
        guard let text = payload else { return nil }
        return QRGenerator.image(for: text, color: UIColor(color))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Tipo de código") {
                    Picker("Tipo", selection: $kind) {
                        ForEach(QRKind.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.menu)
                }

                Section("Contenido") { fields }

                Section("Color") {
                    ColorPicker("Color del QR", selection: $color, supportsOpacity: false)
                }

                Section("Tu código") {
                    if let img = qrImage {
                        VStack(spacing: 14) {
                            Image(uiImage: img)
                                .interpolation(.none)
                                .resizable()
                                .scaledToFit()
                                .frame(maxWidth: 280)
                                .padding(12)
                                .background(Color.white)

                            HStack(spacing: 12) {
                                ShareLink(item: Image(uiImage: img),
                                          preview: SharePreview("Código QR", image: Image(uiImage: img))) {
                                    Label("Compartir", systemImage: "square.and.arrow.up")
                                }
                                .buttonStyle(.bordered)

                                Button {
                                    ImageSaver.save(img) { ok in
                                        savedMessage = ok ? "Guardado en Fotos" : "No se pudo guardar"
                                    }
                                } label: {
                                    Label("Guardar", systemImage: "square.and.arrow.down")
                                }
                                .buttonStyle(.borderedProminent)
                            }
                            if let savedMessage {
                                Text(savedMessage).font(.footnote).foregroundStyle(.secondary)
                            }
                        }
                        .frame(maxWidth: .infinity)
                    } else {
                        Text("Escribe algo para comenzar.").foregroundStyle(.secondary)
                    }
                }

                // Etapa 3: aquí irá el banner de AdMob (ver ios/README.md).
            }
            .navigationTitle("Crear tu QR")
            .onChange(of: kind) { _ in savedMessage = nil }
        }
    }

    // Campos que cambian según el tipo elegido.
    @ViewBuilder private var fields: some View {
        switch kind {
        case .url:
            TextField("https://ejemplo.com", text: $input.text, axis: .vertical)
                .textInputAutocapitalization(.never).keyboardType(.URL).autocorrectionDisabled()
        case .wifi:
            TextField("Nombre de la red", text: $input.ssid).autocorrectionDisabled()
            SecureField("Contraseña", text: $input.password)
            Picker("Seguridad", selection: $input.security) {
                Text("WPA").tag("WPA"); Text("WEP").tag("WEP"); Text("Sin contraseña").tag("nopass")
            }
        case .whatsapp:
            TextField("Número con código de país", text: $input.phone).keyboardType(.phonePad)
            TextField("Mensaje (opcional)", text: $input.message, axis: .vertical)
        case .email:
            TextField("Correo", text: $input.email)
                .textInputAutocapitalization(.never).keyboardType(.emailAddress).autocorrectionDisabled()
            TextField("Asunto", text: $input.subject)
            TextField("Mensaje", text: $input.body, axis: .vertical)
        case .phone:
            TextField("Número", text: $input.phone).keyboardType(.phonePad)
        case .sms:
            TextField("Número", text: $input.phone).keyboardType(.phonePad)
            TextField("Mensaje", text: $input.message, axis: .vertical)
        }
    }
}

/// Guarda una imagen en el carrete (requiere NSPhotoLibraryAddUsageDescription).
final class ImageSaver: NSObject {
    private var completion: ((Bool) -> Void)?
    private static var current: ImageSaver?   // mantiene vivo el objeto hasta terminar

    static func save(_ image: UIImage, completion: @escaping (Bool) -> Void) {
        let saver = ImageSaver()
        saver.completion = completion
        current = saver
        UIImageWriteToSavedPhotosAlbum(image, saver, #selector(saver.done(_:error:context:)), nil)
    }

    @objc private func done(_ image: UIImage, error: Error?, context: UnsafeRawPointer) {
        completion?(error == nil)
        ImageSaver.current = nil
    }
}

#Preview { ContentView() }
