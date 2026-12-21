import Foundation
import ImageIO
import UniformTypeIdentifiers

let root = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
func encode(_ name: String, _ count: Int, _ delay: Double, input: (Int) -> URL) {
    let target = root.appendingPathComponent("docs/qa/\(name).gif")
    guard let output = CGImageDestinationCreateWithURL(target as CFURL, UTType.gif.identifier as CFString, count, nil) else { fatalError("GIF output failed") }
    CGImageDestinationSetProperties(output, [kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFLoopCount: 0]] as CFDictionary)
    for index in 0..<count {
        autoreleasepool {
            let path = input(index)
            guard let source = CGImageSourceCreateWithURL(path as CFURL, nil), let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else { fatalError("Missing frame \(path)") }
            CGImageDestinationAddImage(output,image,[kCGImagePropertyGIFDictionary:[kCGImagePropertyGIFDelayTime: delay]] as CFDictionary)
        }
    }
    guard CGImageDestinationFinalize(output) else { fatalError("GIF encoding failed") }
    print(target.path)
}
if CommandLine.arguments.count == 2 {
    let folder = URL(fileURLWithPath: CommandLine.arguments[1])
    encode("v14-drive",75,0.07) { folder.appendingPathComponent("ride-\($0).png") }
    if FileManager.default.fileExists(atPath: folder.appendingPathComponent("run-0.png").path) {
        encode("v14-runners",80,0.04) { folder.appendingPathComponent("run-\($0).png") }
    }
} else {
    encode("v12-motion",24,0.1) { URL(fileURLWithPath: String(format: "/tmp/drive_v12_frames/frame-%02d.png",$0)) }
}
