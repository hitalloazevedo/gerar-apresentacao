// Lê os QR codes de uma imagem e imprime o conteúdo, para conferir o link antes de pôr no slide.
// Uso: swift ler-qr.swift <imagem.png>
import CoreImage
import Foundation

guard CommandLine.arguments.count > 1, let img = CIImage(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1])) else {
    FileHandle.standardError.write("uso: ler-qr.swift <imagem>\n".data(using: .utf8)!); exit(2)
}
let det = CIDetector(ofType: CIDetectorTypeQRCode, context: nil, options: [CIDetectorAccuracy: CIDetectorAccuracyHigh])!
let found = det.features(in: img).compactMap { ($0 as? CIQRCodeFeature)?.messageString }
if found.isEmpty { print("nenhum QR code encontrado"); exit(1) }
found.forEach { print($0) }
