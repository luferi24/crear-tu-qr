# Crear tu QR · app para iPhone

Código base en SwiftUI (iOS 16 o superior). Genera códigos QR de 6 tipos (enlace, WiFi, WhatsApp, email, teléfono y SMS), con color a elección, y permite compartirlos o guardarlos en Fotos. Replica la lógica del sitio web.

> **Estado:** el código se escribió sin poder compilarlo (no había Xcode disponible). Es probable que haya que corregir algún detalle menor en la primera compilación.

## Qué necesitas
- Una Mac con **Xcode** (gratis en la Mac App Store).
- Una cuenta de **Apple Developer** (US$99 al año) para publicar en la App Store. Para probar en tu propio iPhone basta con un Apple ID gratis.

## Cómo abrirlo en Xcode

**Opción A, con XcodeGen (rápida):**
1. En la Mac, instala la herramienta: `brew install xcodegen`
2. Abre `ios/project.yml` y cambia `com.tunombre` por tu identificador (por ejemplo `cl.tunombre`).
3. En la carpeta `ios`, ejecuta `xcodegen`. Se crea `CrearTuQR.xcodeproj`.
4. Ábrelo, elige tu iPhone o un simulador y presiona ▶.

**Opción B, a mano:**
1. En Xcode: **File → New → Project → iOS → App** (Interface: SwiftUI, Language: Swift), nombre `CrearTuQR`.
2. Borra los archivos `.swift` que crea Xcode y arrastra los 4 de `ios/CrearTuQR/`.
3. En **Info**, agrega la clave `Privacy - Photo Library Additions Usage Description` con el texto "Para guardar tus códigos QR en Fotos."

## Hoja de ruta

| Etapa | Qué incluye | Notas |
|---|---|---|
| **1. Base** (este código) | Generador de 6 tipos, color, compartir, guardar en Fotos | Listo para compilar y probar |
| **2. Funciones propias** | Historial de QR creados, favoritos, escáner con la cámara, modo oscuro cuidado | Apple suele rechazar apps que son solo una web envuelta; estas funciones ayudan a que la aprueben |
| **3. Anuncios** | Banner con **Google AdMob** y pantalla de consentimiento (UMP / App Tracking Transparency) | AdSense es solo para sitios web; en apps se usa AdMob. Usa los IDs de prueba hasta publicar |
| **4. Publicación** | Ícono 1024×1024, capturas, ficha en App Store Connect, etiquetas de privacidad, TestFlight, envío a revisión | La política de privacidad puede ser la del sitio (`privacidad.html`) |

## Pendientes antes de publicar
- Reemplazar `com.tunombre` por tu identificador real.
- Ícono de la app (puedes partir del que usa el sitio web).
- Actualizar la política de privacidad para mencionar la app y AdMob.
- Aplicar el código de AdMob solo con IDs de prueba hasta que Apple apruebe la app.
