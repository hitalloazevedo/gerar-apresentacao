// Gera as imagens de apoio da demo em vídeo: cartelas de abertura/fechamento e o fundo com legenda de cada cena.
// Desenhado em CoreText/AppKit porque o ffmpeg do Homebrew costuma vir sem freetype (sem o filtro drawtext).
//
// Uso: swift cartelas.swift <config.json> <pasta-saida>
// Exemplo de configuração: exemplo-cartelas.json (ao lado deste arquivo).
//
// Cores aceitas nos spans: "texto", "destaque", "suave", "fundo" ou um hex (#RRGGBB).

import AppKit
import CoreText

struct Span: Decodable { let t: String; let negrito: Bool?; let cor: String? }
struct Bloco: Decodable { let spans: [Span]; let tamanho: Double; let y: Double; let kern: Double? }
struct Cartela: Decodable { let arquivo: String; let logoY: Double?; let logoTamanho: Double?; let blocos: [Bloco] }
struct Legenda: Decodable { let arquivo: String; let passo: String?; let texto: String }
struct Config: Decodable {
    let largura: Int?
    let altura: Int?
    let fontes: [String]?            // arquivos .ttf/.otf/.woff para registrar antes de usar
    let fonteRegular: String         // nome PostScript (o script lista os registrados)
    let fonteNegrito: String
    let cores: [String: String]      // fundo, texto, destaque, suave
    let logo: String?                // PNG ou SVG; vai ao lado da marca quando a cartela tem logoY
    let marca: [Span]?               // nome da marca ao lado do logo
    let cartelas: [Cartela]?
    let legendas: [Legenda]?
    let legendaX: Double?            // padrão 160 (alinha com a tela da cena)
    let legendaY: Double?            // centro vertical da legenda; padrão 1010
    let legendaTamanho: Double?      // padrão 44
    let legendaMaxX: Double?         // padrão largura - 160
}

func die(_ msg: String) -> Never { FileHandle.standardError.write((msg + "\n").data(using: .utf8)!); exit(1) }

let args = CommandLine.arguments
guard args.count == 3 else { die("uso: cartelas.swift <config.json> <pasta-saida>") }
let cfgURL = URL(fileURLWithPath: args[1])
let cfg: Config
do { cfg = try JSONDecoder().decode(Config.self, from: Data(contentsOf: cfgURL)) } catch { die("config inválida: \(error)") }
let outDir = args[2]
try? FileManager.default.createDirectory(atPath: outDir, withIntermediateDirectories: true)
let baseDir = cfgURL.deletingLastPathComponent()
func resolve(_ p: String) -> String { p.hasPrefix("/") ? p : baseDir.appendingPathComponent(p).path }

// Fontes
for f in cfg.fontes ?? [] {
    guard let data = try? Data(contentsOf: URL(fileURLWithPath: resolve(f))) as CFData,
          let descs = CTFontManagerCreateFontDescriptorsFromData(data) as? [CTFontDescriptor] else { die("não li a fonte \(f)") }
    for d in descs {
        let font = CTFontCreateWithFontDescriptor(d, 12, nil)
        CTFontManagerRegisterGraphicsFont(CTFontCopyGraphicsFont(font, nil), nil)
        print("fonte registrada: \(CTFontCopyPostScriptName(font) as String)")
    }
}
func font(_ size: CGFloat, _ bold: Bool) -> NSFont {
    let name = bold ? cfg.fonteNegrito : cfg.fonteRegular
    if let f = NSFont(name: name, size: size) { return f }
    die("fonte \(name) não encontrada; use um dos nomes PostScript listados acima")
}

// Cores
func hex(_ s: String) -> NSColor {
    var h = s; if h.hasPrefix("#") { h.removeFirst() }
    guard h.count == 6, let v = UInt32(h, radix: 16) else { die("cor inválida: \(s)") }
    return NSColor(srgbRed: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255, blue: CGFloat(v & 0xFF) / 255, alpha: 1)
}
func color(_ name: String?) -> NSColor {
    let n = name ?? "texto"
    if n.hasPrefix("#") { return hex(n) }
    guard let v = cfg.cores[n] else { die("cor \(n) não está em cores") }
    return hex(v)
}

let W = cfg.largura ?? 1920, H = cfg.altura ?? 1080

func runs(_ spans: [Span], _ size: CGFloat, kern: CGFloat = 0) -> NSAttributedString {
    let m = NSMutableAttributedString()
    for s in spans {
        m.append(NSAttributedString(string: s.t, attributes: [.font: font(size, s.negrito ?? false), .foregroundColor: color(s.cor), .kern: kern * size]))
    }
    return m
}

// Desenha com y para baixo, como na tela.
func canvas(_ name: String, _ draw: (CGContext) -> Void) {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: W, pixelsHigh: H, bitsPerSample: 8, samplesPerPixel: 4,
                               hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    let base = NSGraphicsContext(bitmapImageRep: rep)!
    let ctx = base.cgContext
    ctx.translateBy(x: 0, y: CGFloat(H)); ctx.scaleBy(x: 1, y: -1)
    NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: true)
    color("fundo").setFill(); ctx.fill(CGRect(x: 0, y: 0, width: W, height: H))
    draw(ctx)
    NSGraphicsContext.current?.flushGraphics()
    let path = outDir + "/" + name
    try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: path))
    print("ok: \(path)")
}

let logo: NSImage? = cfg.logo.map { p in
    guard let img = NSImage(contentsOfFile: resolve(p)) else { die("não abri o logo \(p) (SVG exige macOS 14+; senão use PNG)") }
    return img
}

for c in cfg.cartelas ?? [] {
    canvas(c.arquivo) { _ in
        if let y = c.logoY {
            let size = CGFloat(c.logoTamanho ?? 150)
            let wm = runs(cfg.marca ?? [], size * 0.73, kern: -0.04)
            let gap: CGFloat = logo != nil && wm.length > 0 ? size * 0.2 : 0
            let logoW: CGFloat = logo != nil ? size : 0
            let total = logoW + gap + wm.size().width
            let x0 = (CGFloat(W) - total) / 2
            logo?.draw(in: NSRect(x: x0, y: CGFloat(y), width: size, height: size), from: .zero, operation: .sourceOver, fraction: 1, respectFlipped: true, hints: nil)
            wm.draw(at: CGPoint(x: x0 + logoW + gap, y: CGFloat(y) + (size - wm.size().height) / 2))
        }
        for b in c.blocos {
            let s = runs(b.spans, CGFloat(b.tamanho), kern: CGFloat(b.kern ?? 0))
            if s.size().width > CGFloat(W) - 160 { die("texto longo demais em \(c.arquivo): \(s.string)") }
            s.draw(at: CGPoint(x: (CGFloat(W) - s.size().width) / 2, y: CGFloat(b.y)))
        }
    }
}

let capX = CGFloat(cfg.legendaX ?? 160), capY = CGFloat(cfg.legendaY ?? 1010)
let capSize = CGFloat(cfg.legendaTamanho ?? 44), capMax = CGFloat(cfg.legendaMaxX ?? Double(W - 160))
for l in cfg.legendas ?? [] {
    canvas(l.arquivo) { ctx in
        var x = capX
        if let p = l.passo, !p.isEmpty {
            // Número do passo num círculo da cor de destaque.
            let d = capSize * 1.45
            color("destaque").setFill(); ctx.fillEllipse(in: CGRect(x: x, y: capY - d / 2, width: d, height: d))
            let n = runs([Span(t: p, negrito: true, cor: "fundo")], capSize * 0.82)
            n.draw(at: CGPoint(x: x + (d - n.size().width) / 2, y: capY - n.size().height / 2))
            x += d + capSize * 0.55
        }
        let m = runs([Span(t: l.texto, negrito: false, cor: "texto")], capSize, kern: -0.01)
        if x + m.size().width > capMax { die("legenda longa demais (\(l.arquivo)): encurte \"\(l.texto)\"") }
        m.draw(at: CGPoint(x: x, y: capY - m.size().height / 2))
    }
}
