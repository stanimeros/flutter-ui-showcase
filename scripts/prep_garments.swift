// Cuts garments out of photos with macOS Vision (subject lifting, macOS 14+),
// trims to the subject and writes transparent PNGs. Runs fully offline.
//
//   swift scripts/prep_garments.swift <raw_dir> [out_dir]
//
// Name the raw files by slug (coat.jpg, puffer_1.png …); the output keeps the
// stem: <out_dir>/<stem>.png. Default out_dir: assets/wardrobe_2050/products.
import AppKit
import CoreImage
import Vision

let args = CommandLine.arguments
guard args.count >= 2 else {
    print("usage: swift scripts/prep_garments.swift <raw_dir> [out_dir]")
    exit(1)
}
let inDir = URL(fileURLWithPath: args[1])
let outDir = URL(fileURLWithPath: args.count > 2 ? args[2] : "assets/wardrobe_2050/products")
try FileManager.default.createDirectory(at: outDir, withIntermediateDirectories: true)

let exts: Set<String> = ["jpg", "jpeg", "png", "webp", "heic", "avif"]
let files = try FileManager.default
    .contentsOfDirectory(at: inDir, includingPropertiesForKeys: nil)
    .filter { exts.contains($0.pathExtension.lowercased()) }
    .sorted { $0.lastPathComponent < $1.lastPathComponent }
let context = CIContext()
let maxHeight: CGFloat = 1400

for file in files {
    let name = file.deletingPathExtension().lastPathComponent
    guard let image = CIImage(contentsOf: file, options: [.applyOrientationProperty: true]) else {
        print("skip \(file.lastPathComponent): unreadable")
        continue
    }
    let request = VNGenerateForegroundInstanceMaskRequest()
    let handler = VNImageRequestHandler(ciImage: image)
    do {
        try handler.perform([request])
        guard let result = request.results?.first else {
            print("skip \(file.lastPathComponent): no subject found")
            continue
        }
        let buffer = try result.generateMaskedImage(
            ofInstances: result.allInstances,
            from: handler,
            croppedToInstancesExtent: true
        )
        var cut = CIImage(cvPixelBuffer: buffer)
        if cut.extent.height > maxHeight {
            let s = maxHeight / cut.extent.height
            cut = cut.transformed(by: CGAffineTransform(scaleX: s, y: s))
        }
        let out = outDir.appendingPathComponent("\(name).png")
        try context.writePNGRepresentation(
            of: cut,
            to: out,
            format: .RGBA8,
            colorSpace: CGColorSpace(name: CGColorSpace.sRGB)!
        )
        print("ok   \(file.lastPathComponent) → \(out.path) (\(Int(cut.extent.width))×\(Int(cut.extent.height)))")
    } catch {
        print("fail \(file.lastPathComponent): \(error.localizedDescription)")
    }
}
