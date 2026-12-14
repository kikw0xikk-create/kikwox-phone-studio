import AppKit
import CoreGraphics
// Render PNG through the native AppKit image decoder, using a fully opaque RGB bitmap.
let input = URL(fileURLWithPath: CommandLine.arguments[1])
let output = URL(fileURLWithPath: CommandLine.arguments[2])
guard let image = NSImage(contentsOf: input) else { fatalError("SVG decode failed") }
let size = 1024
guard let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: size*4, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { fatalError("context") }
ctx.setFillColor(red: 0.04, green: 0.07, blue: 0.14, alpha: 1)
ctx.fill(CGRect(x:0,y:0,width:size,height:size))
NSGraphicsContext.saveGraphicsState()
NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
image.draw(in: NSRect(x:0,y:0,width:size,height:size), from:.zero, operation:.sourceOver, fraction:1)
NSGraphicsContext.restoreGraphicsState()
guard let rendered = ctx.makeImage(), let data = NSBitmapImageRep(cgImage:rendered).representation(using:.png,properties:[:]) else { fatalError("PNG encoding") }
try data.write(to:output)
