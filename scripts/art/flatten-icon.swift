import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

enum ExportError: Error {
    case arguments, unreadable, invalidDimensions, context, image, destination, write
}

func export() throws {
    let args = CommandLine.arguments
    guard args.count == 3 else { throw ExportError.arguments }
    let input = URL(fileURLWithPath: args[1])
    let output = URL(fileURLWithPath: args[2])
    guard let source = CGImageSourceCreateWithURL(input as CFURL, nil),
          let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else {
        throw ExportError.unreadable
    }
    guard image.width == 1024, image.height == 1024 else { throw ExportError.invalidDimensions }
    guard let space = CGColorSpace(name: CGColorSpace.sRGB),
          let context = CGContext(data: nil, width: image.width, height: image.height,
                                  bitsPerComponent: 8, bytesPerRow: 0, space: space,
                                  bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else {
        throw ExportError.context
    }
    let bounds = CGRect(x: 0, y: 0, width: image.width, height: image.height)
    context.setFillColor(red: 5.0 / 255, green: 8.0 / 255, blue: 18.0 / 255, alpha: 1)
    context.fill(bounds)
    context.draw(image, in: bounds)
    guard let flattened = context.makeImage() else { throw ExportError.image }
    guard let destination = CGImageDestinationCreateWithURL(output as CFURL, UTType.png.identifier as CFString, 1, nil) else {
        throw ExportError.destination
    }
    CGImageDestinationAddImage(destination, flattened, nil)
    guard CGImageDestinationFinalize(destination) else { throw ExportError.write }
}

try export()
