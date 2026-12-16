import SwiftUI
import PhotosUI
import UniformTypeIdentifiers

@main
struct PrintMacApp: App {
    @State private var m = Model()

    init() { NSApplication.shared.setActivationPolicy(.regular) }

    var body: some Scene {
        WindowGroup("Print GNIX") {
            HStack(spacing: 0) {
                Controls(m: m).frame(width: 280)
                Divider()
                Preview(m: m)
            }
            .frame(minWidth: 1000, minHeight: 640)
        }
    }
}

@Observable final class Model {
    var useMockup = true
    var wallpaper = false // MacBook: print como janela sobre o papel de parede
    var bgImage: NSImage?
    var bgBlur = 0.0
    var c1 = Color(red: 0.36, green: 0.27, blue: 0.95)
    var c2 = Color(red: 0.95, green: 0.35, blue: 0.60)
    var angle = 45.0
    var scale = 0.85
    var radius = 28.0
    var shadow = 0.5
    var lightOn = true
    var lightX = 0.25
    var lightY = 0.15
    var lightIntensity = 0.45
    var lightSize = 0.6

    var shotZoom = 1.0
    var shotOffset = CGSize.zero
    var dragBase: CGSize?

    var image: NSImage? { didSet { shotZoom = 1; shotOffset = .zero } }

    func load(_ url: URL) { image = NSImage(contentsOf: url) }

    /// Mantém o print cobrindo a tela do mockup (sem faixas pretas).
    func clampOffset() {
        let ratio = image.map { $0.size.width / max($0.size.height, 1) } ?? 1
        let fillW = max(screenW, screenH * ratio) * shotZoom
        let fillH = max(screenH, screenW / ratio) * shotZoom
        let mx = (fillW - screenW) / 2, my = (fillH - screenH) / 2
        shotOffset = CGSize(width: min(max(shotOffset.width, -mx), mx),
                            height: min(max(shotOffset.height, -my), my))
    }
}

let screenW = 1436.0, screenH = 886.0

let canvasW = 1920.0, canvasH = 1200.0

func resourceImage(_ name: String) -> NSImage {
    #if SWIFT_PACKAGE
    let bundle = Bundle.module
    #else
    let bundle = Bundle.main
    #endif
    guard let url = bundle.url(forResource: name, withExtension: "png"),
          let img = NSImage(contentsOf: url) else { fatalError("\(name).png ausente") }
    return img
}
let mockupImage = resourceImage("mockup")
let wallpaperImage = resourceImage("wallpaper") // tela do mockup_notebook_4k.png

struct SceneView: View {
    let m: Model

    var body: some View {
        ZStack {
            let r = m.angle * .pi / 180
            if let bg = m.bgImage {
                // scale 1.1 esconde a borda clara que o blur deixa nas pontas
                Image(nsImage: bg).resizable().scaledToFill()
                    .frame(width: canvasW, height: canvasH).clipped()
                    .scaleEffect(1.1).blur(radius: m.bgBlur)
            } else {
                LinearGradient(colors: [m.c1, m.c2],
                               startPoint: UnitPoint(x: 0.5 - cos(r) / 2, y: 0.5 - sin(r) / 2),
                               endPoint: UnitPoint(x: 0.5 + cos(r) / 2, y: 0.5 + sin(r) / 2))
            }
            if m.useMockup { laptop.scaleEffect(m.scale) } else { flat.scaleEffect(m.scale) }
            if m.lightOn {
                RadialGradient(colors: [.white.opacity(m.lightIntensity), .clear],
                               center: UnitPoint(x: m.lightX, y: m.lightY),
                               startRadius: 0, endRadius: canvasW * m.lightSize)
                    .allowsHitTesting(false)
            }
        }
        .frame(width: canvasW, height: canvasH)
        .clipped()
    }

    @ViewBuilder private var shot: some View {
        if let img = m.image {
            Image(nsImage: img).resizable().scaledToFill()
                .scaleEffect(m.useMockup && !m.wallpaper ? m.shotZoom : 1)
                .offset(m.useMockup && !m.wallpaper ? m.shotOffset : .zero)
        } else {
            ZStack { Color(white: 0.12); Text("Arraste uma imagem aqui").font(.system(size: 28)).foregroundStyle(.white.opacity(0.5)) }
        }
    }

    private var laptop: some View {
        ZStack(alignment: .topLeading) {
            Group {
                if m.wallpaper {
                    ZStack {
                        Image(nsImage: wallpaperImage).resizable().scaledToFill()
                        shot.frame(width: fit(screenW * 0.78, screenH * 0.78).width,
                                   height: fit(screenW * 0.78, screenH * 0.78).height)
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(.white.opacity(0.18), lineWidth: 1))
                            .shadow(color: .black.opacity(0.55), radius: 40, y: 20)
                    }
                } else { shot }
            }
            .frame(width: screenW, height: screenH).clipped().offset(x: 242, y: 97)
            Image(nsImage: mockupImage).resizable().frame(width: canvasW, height: canvasH)
        }
        .frame(width: canvasW, height: canvasH)
    }

    /// Maior tamanho com a proporção do print que cabe em w x h.
    private func fit(_ w: Double, _ h: Double) -> CGSize {
        let ratio = m.image.map { $0.size.width / max($0.size.height, 1) } ?? 1.6
        return ratio >= w / h ? CGSize(width: w, height: w / ratio) : CGSize(width: h * ratio, height: h)
    }

    private var flat: some View {
        shot
            .frame(width: fit(canvasW * 0.8, canvasH * 0.8).width,
                   height: fit(canvasW * 0.8, canvasH * 0.8).height)
            .clipShape(RoundedRectangle(cornerRadius: m.radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: m.radius, style: .continuous).stroke(.white.opacity(0.25), lineWidth: 1.5))
            .shadow(color: .black.opacity(m.shadow), radius: 60, y: 30)
    }
}

struct Preview: View {
    let m: Model
    @State private var size = CGSize(width: canvasW, height: canvasH)
    var body: some View {
        GeometryReader { g in
            let s = min(g.size.width / canvasW, g.size.height / canvasH)
            SceneView(m: m)
                .scaleEffect(s)
                .frame(width: canvasW * s, height: canvasH * s)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .onChange(of: g.size, initial: true) { _, n in size = n }
        }
        .padding(20)
        .gesture(DragGesture().onChanged { v in
            guard m.useMockup, !m.wallpaper, m.image != nil else { return }
            // translation está em pontos da preview; converte para pontos do canvas
            let k = min(size.width / canvasW, size.height / canvasH) * m.scale
            let base = m.dragBase ?? m.shotOffset
            m.dragBase = base
            m.shotOffset = CGSize(width: base.width + v.translation.width / k,
                                  height: base.height + v.translation.height / k)
            m.clampOffset()
        }.onEnded { _ in m.dragBase = nil })
        .dropDestination(for: URL.self) { urls, _ in
            guard let u = urls.first else { return false }
            m.load(u); return true
        }
    }
}

struct Controls: View {
    @Bindable var m: Model
    @State private var photo: PhotosPickerItem?

    var body: some View {
        Form {
            Section("Imagem") {
                Button("Escolher do Mac…") { pickFile() }
                PhotosPicker("Escolher do Fotos…", selection: $photo, matching: .images)
                Picker("Moldura", selection: $m.useMockup) {
                    Text("MacBook").tag(true); Text("Simples").tag(false)
                }.pickerStyle(.segmented)
                slider("Zoom", $m.scale, 0.4...1.1)
                if m.useMockup { Toggle("Janela no papel de parede", isOn: $m.wallpaper) }
                if m.useMockup && !m.wallpaper {
                    slider("Zoom do print", $m.shotZoom, 1...3)
                        .onChange(of: m.shotZoom) { m.clampOffset() }
                    Button("Centralizar print") { m.shotZoom = 1; m.shotOffset = .zero }
                        .disabled(m.image == nil)
                }
                if !m.useMockup { slider("Bordas", $m.radius, 0...120); slider("Sombra", $m.shadow, 0...1) }
            }
            Section("Fundo") {
                Button("Imagem de fundo…") { pickBackground() }
                if m.bgImage != nil {
                    slider("Desfoque", $m.bgBlur, 0...80)
                    Button("Remover imagem de fundo") { m.bgImage = nil }
                }
                ColorPicker("Cor 1", selection: $m.c1)
                ColorPicker("Cor 2", selection: $m.c2)
                slider("Ângulo", $m.angle, 0...360)
                HStack { ForEach(presets, id: \.0) { p in
                    Circle().fill(LinearGradient(colors: [p.1, p.2], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(width: 26, height: 26).onTapGesture { m.c1 = p.1; m.c2 = p.2 }
                } }
            }
            Section("Luz") {
                Toggle("Ativar", isOn: $m.lightOn)
                slider("Intensidade", $m.lightIntensity, 0...1)
                slider("Tamanho", $m.lightSize, 0.1...1.5)
                slider("Posição X", $m.lightX, 0...1)
                slider("Posição Y", $m.lightY, 0...1)
            }
            Section {
                Button("Exportar PNG…") { export() }.disabled(m.image == nil)
                Button("Copiar") { copy() }.disabled(m.image == nil)
            }
        }
        .formStyle(.grouped)
        .onChange(of: photo) { _, item in
            Task {
                if let d = try? await item?.loadTransferable(type: Data.self) { m.image = NSImage(data: d) }
            }
        }
    }

    private let presets: [(String, Color, Color)] = [
        ("a", Color(red: 0.36, green: 0.27, blue: 0.95), Color(red: 0.95, green: 0.35, blue: 0.60)),
        ("b", Color(red: 0.05, green: 0.60, blue: 0.95), Color(red: 0.20, green: 0.90, blue: 0.65)),
        ("c", Color(red: 1.00, green: 0.55, blue: 0.20), Color(red: 0.95, green: 0.20, blue: 0.35)),
        ("d", Color(white: 0.10), Color(white: 0.35)),
        ("e", Color(white: 0.98), Color(white: 0.80)),
    ]

    private func slider(_ t: String, _ v: Binding<Double>, _ r: ClosedRange<Double>) -> some View {
        LabeledContent(t) { Slider(value: v, in: r) }
    }

    private func pickFile() {
        let p = NSOpenPanel()
        p.allowedContentTypes = [.image]
        if p.runModal() == .OK, let u = p.url { m.load(u) }
    }

    private func pickBackground() {
        let p = NSOpenPanel()
        p.allowedContentTypes = [.image]
        if p.runModal() == .OK, let u = p.url { m.bgImage = NSImage(contentsOf: u) }
    }

    @MainActor private func render() -> NSImage? {
        let r = ImageRenderer(content: SceneView(m: m))
        r.scale = 2 // 3840x2400
        return r.nsImage
    }

    @MainActor private func export() {
        guard let img = render(), let tiff = img.tiffRepresentation,
              let png = NSBitmapImageRep(data: tiff)?.representation(using: .png, properties: [:]) else { return }
        let p = NSSavePanel()
        p.allowedContentTypes = [.png]
        p.nameFieldStringValue = "print.png"
        if p.runModal() == .OK, let u = p.url {
            do { try png.write(to: u) } catch { NSAlert(error: error).runModal() }
        }
    }

    @MainActor private func copy() {
        guard let img = render() else { return }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.writeObjects([img])
    }
}
