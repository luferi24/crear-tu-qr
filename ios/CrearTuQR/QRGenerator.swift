import UIKit
import CoreImage
import CoreImage.CIFilterBuiltins

enum QRGenerator {

    private static let context = CIContext()

    /// Genera la imagen del QR con el color elegido sobre fondo blanco.
    /// - Parameters:
    ///   - text: contenido a codificar.
    ///   - color: color de los módulos (conviene oscuro para que se lea bien).
    ///   - side: lado final de la imagen en píxeles.
    static func image(for text: String, color: UIColor, side: CGFloat = 1024) -> UIImage? {
        let qr = CIFilter.qrCodeGenerator()
        qr.message = Data(text.utf8)
        qr.correctionLevel = "M"
        guard let raw = qr.outputImage else { return nil }

        // Escala sin suavizar para que los cuadros queden nítidos.
        let scale = side / raw.extent.width
        let scaled = raw.samplingNearest()
            .transformed(by: CGAffineTransform(scaleX: scale, y: scale))

        // Pinta los módulos con el color elegido y el fondo de blanco.
        let tint = CIFilter.falseColor()
        tint.inputImage = scaled
        tint.color0 = CIColor(color: color)   // módulos (negro en la salida original)
        tint.color1 = CIColor.white           // fondo
        guard let colored = tint.outputImage,
              let cg = context.createCGImage(colored, from: colored.extent) else { return nil }
        return UIImage(cgImage: cg)
    }
}
