import Foundation

/// Tipos de código QR que soporta la app (los mismos que el sitio web).
enum QRKind: String, CaseIterable, Identifiable {
    case url, wifi, whatsapp, email, phone, sms

    var id: String { rawValue }

    var title: String {
        switch self {
        case .url: return "Enlace"
        case .wifi: return "WiFi"
        case .whatsapp: return "WhatsApp"
        case .email: return "Email"
        case .phone: return "Teléfono"
        case .sms: return "SMS"
        }
    }
}

/// Datos que escribe la persona. Cada tipo usa solo los campos que necesita.
struct QRInput {
    var text = ""          // enlace o texto
    var ssid = ""          // WiFi: nombre de la red
    var password = ""      // WiFi: contraseña
    var security = "WPA"   // WiFi: WPA, WEP o nopass
    var phone = ""         // WhatsApp, teléfono y SMS
    var message = ""       // WhatsApp y SMS
    var email = ""         // Email: destinatario
    var subject = ""       // Email: asunto
    var body = ""          // Email: mensaje
}

enum QRPayload {

    /// Devuelve el texto que se codifica en el QR, o nil si falta lo esencial.
    static func make(_ kind: QRKind, _ i: QRInput) -> String? {
        switch kind {
        case .url:
            let t = i.text.trimmed
            return t.isEmpty ? nil : t

        case .wifi:
            let ssid = i.ssid.trimmed
            guard !ssid.isEmpty else { return nil }
            let pass = i.security == "nopass" ? "" : i.password
            return "WIFI:T:\(i.security);S:\(wifiEscape(ssid));P:\(wifiEscape(pass));;"

        case .whatsapp:
            let digits = i.phone.filter { $0.isNumber }
            guard !digits.isEmpty else { return nil }
            let msg = i.message.trimmed
            return msg.isEmpty
                ? "https://wa.me/\(digits)"
                : "https://wa.me/\(digits)?text=\(urlEncode(msg))"

        case .email:
            let to = i.email.trimmed
            guard !to.isEmpty else { return nil }
            return "mailto:\(to)?subject=\(urlEncode(i.subject))&body=\(urlEncode(i.body))"

        case .phone:
            let p = i.phone.trimmed
            return p.isEmpty ? nil : "tel:\(p)"

        case .sms:
            let p = i.phone.trimmed
            return p.isEmpty ? nil : "SMSTO:\(p):\(i.message)"
        }
    }

    // MARK: - Ayudas

    /// Escapa los caracteres especiales del formato WiFi: \ ; , : "
    private static func wifiEscape(_ s: String) -> String {
        var out = ""
        for ch in s {
            if "\\;,:\"".contains(ch) { out.append("\\") }
            out.append(ch)
        }
        return out
    }

    /// Codifica texto para usarlo dentro de una URL (deja pasar solo letras, números y - . _ ~).
    private static func urlEncode(_ s: String) -> String {
        var allowed = CharacterSet.alphanumerics
        allowed.insert(charactersIn: "-._~")
        return s.addingPercentEncoding(withAllowedCharacters: allowed) ?? s
    }
}

private extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
}
