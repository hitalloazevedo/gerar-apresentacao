// Mídias estáticas para slides (macOS: PDFKit + CoreImage, sem dependências).
//
// Uso:
//   swift midia.swift pdf <entrada.pdf> <saida.png> <largura_px> [pagina=1]
//       Rasteriza uma página do PDF sobre fundo branco. Use também para PDFs "mascarados":
//       a imagem só leva o que se vê, e a camada de texto (que pode conter os dados reais) fica para trás.
//   swift midia.swift qr <texto-ou-url> <saida.png> <lado_px> [cor_hex=#000000]
//       QR code com correção de erro Q, zona de silêncio de 4 módulos e pixels nítidos.
//       Confira depois com: swift ler-qr.swift <saida.png>

import Foundation
import PDFKit
import CoreImage
import AppKit

func savePNG(_ cg: CGImage, _ path: String) {
    let data = NSBitmapImageRep(cgImage: cg).representation(using: .png, properties: [:])!
    try! data.write(to: URL(fileURLWithPath: path))
}

func hex(_ s: String) -> (CGFloat, CGFloat, CGFloat) {
    var h = s.trimmingCharacters(in: .whitespaces)
    if h.hasPrefix("#") { h.removeFirst() }
    guard h.count == 6, let v = UInt32(h, radix: 16) else { fatalError("cor inválida: \(s)") }
    return (CGFloat((v >> 16) & 0xFF) / 255, CGFloat((v >> 8) & 0xFF) / 255, CGFloat(v & 0xFF) / 255)
}

let args = CommandLine.arguments
guard args.count >= 5 else {
    FileHandle.standardError.write("uso: midia.swift pdf <in.pdf> <out.png> <largura> [pagina] | qr <texto> <out.png> <lado> [cor]\n".data(using: .utf8)!)
    exit(2)
}

switch args[1] {
case "pdf":
    guard let doc = PDFDocument(url: URL(fileURLWithPath: args[2])) else { fatalError("não abri o PDF: \(args[2])") }
    let pageIndex = (args.count > 5 ? Int(args[5])! : 1) - 1
    guard let page = doc.page(at: pageIndex) else { fatalError("o PDF tem \(doc.pageCount) página(s)") }
    let box = page.bounds(for: .mediaBox)
    let width = Int(args[4])!
    let scale = CGFloat(width) / box.width
    let height = Int((box.height * scale).rounded())
    let ctx = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                        space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
    ctx.fill(CGRect(x: 0, y: 0, width: width, height: height))
    ctx.interpolationQuality = .high
    ctx.scaleBy(x: scale, y: scale)
    ctx.translateBy(x: -box.origin.x, y: -box.origin.y)
    page.draw(with: .mediaBox, to: ctx)   // conteúdo + anotações (máscaras desenhadas como anotação também saem)
    savePNG(ctx.makeImage()!, args[3])
    print("\(args[3]): \(width)x\(height)")

case "qr":
    let side = Int(args[4])!
    let (r, g, b) = hex(args.count > 5 ? args[5] : "#000000")
    let gen = CIFilter(name: "CIQRCodeGenerator")!
    gen.setValue(args[2].data(using: .utf8), forKey: "inputMessage")
    gen.setValue("Q", forKey: "inputCorrectionLevel")
    let qr = gen.outputImage!
    let color = CIFilter(name: "CIFalseColor")!
    color.setValue(qr, forKey: kCIInputImageKey)
    color.setValue(CIColor(red: r, green: g, blue: b), forKey: "inputColor0")
    color.setValue(CIColor(red: 1, green: 1, blue: 1), forKey: "inputColor1")
    let modules = qr.extent.width
    let quiet: CGFloat = 4
    let scale = floor(CGFloat(side) / (modules + 2 * quiet))
    guard scale >= 1 else { fatalError("lado pequeno demais para \(Int(modules)) módulos") }
    let img = color.outputImage!.samplingNearest().transformed(by: CGAffineTransform(scaleX: scale, y: scale))
    let full = Int(scale * (modules + 2 * quiet))
    let ctx = CGContext(data: nil, width: full, height: full, bitsPerComponent: 8, bytesPerRow: 0,
                        space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
    ctx.fill(CGRect(x: 0, y: 0, width: full, height: full))
    ctx.interpolationQuality = .none
    let cg = CIContext().createCGImage(img, from: img.extent)!
    ctx.draw(cg, in: CGRect(x: scale * quiet, y: scale * quiet, width: img.extent.width, height: img.extent.height))
    savePNG(ctx.makeImage()!, args[3])
    print("\(args[3]): \(full)x\(full), \(Int(modules)) módulos")

default:
    fatalError("modo desconhecido: \(args[1]) (use pdf ou qr)")
}
