import AppKit
import ImageIO

// Blitzbild app icon: a viewfinder (four corner brackets) around three
// rising strokes. The strokes are the quick pass through a folder, the
// middle one carries the yellow of the image cursor. Drawn at 1024 px on
// Apple's icon grid (824 px body, 100 px margin).
let size = 1024
let c = CGContext(data:nil,width:size,height:size,bitsPerComponent:8,bytesPerRow:0,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!

let body = CGRect(x:100,y:100,width:824,height:824)
let ink = CGColor(srgbRed:0.094, green:0.090, blue:0.102, alpha:1)
let ink2 = CGColor(srgbRed:0.150, green:0.145, blue:0.160, alpha:1)
let paper = CGColor(srgbRed:0.957, green:0.953, blue:0.937, alpha:1)
let cursor = CGColor(srgbRed:1.0, green:0.81, blue:0.12, alpha:1)

// Body with a soft drop shadow and a faint top-down sheen.
c.saveGState()
c.setShadow(offset:CGSize(width:0,height:-14), blur:28, color:CGColor(gray:0, alpha:0.35))
c.addPath(CGPath(roundedRect:body,cornerWidth:185,cornerHeight:185,transform:nil))
c.setFillColor(ink); c.fillPath()
c.restoreGState()
c.saveGState()
c.addPath(CGPath(roundedRect:body,cornerWidth:185,cornerHeight:185,transform:nil)); c.clip()
let sheen = CGGradient(colorsSpace:CGColorSpaceCreateDeviceRGB(), colors:[ink2, ink] as CFArray, locations:[0,1])!
c.drawLinearGradient(sheen, start:CGPoint(x:512,y:924), end:CGPoint(x:512,y:100), options:[])
c.restoreGState()

// Geometry in units of the body (s = 824), mirrored from the web mark.
let s = body.width
func p(_ x:CGFloat,_ y:CGFloat) -> CGPoint { CGPoint(x:body.minX + x*s, y:body.minY + y*s) }
let stroke = 0.0664*s

// Corner brackets.
c.setStrokeColor(paper); c.setLineWidth(stroke*0.62); c.setLineCap(.round); c.setLineJoin(.round)
let a:CGFloat = 0.2, b:CGFloat = 0.8, l:CGFloat = 0.13
for (x,y,dx,dy) in [(a,a,1.0,1.0),(b,a,-1.0,1.0),(a,b,1.0,-1.0),(b,b,-1.0,-1.0)] as [(CGFloat,CGFloat,CGFloat,CGFloat)] {
    c.move(to:p(x,y+dy*l)); c.addLine(to:p(x,y)); c.addLine(to:p(x+dx*l,y)); c.strokePath()
}

// Three rising strokes, the middle one longer and in cursor yellow.
let gap = stroke*1.75/s
let lengths:[CGFloat] = [0.30,0.44,0.30]
let r = 1/CGFloat(2).squareRoot()
for (i,len) in lengths.enumerated() {
    let off = CGFloat(i-1)*gap
    // Offset perpendicular to the strokes (down-right), strokes run up-right.
    let cx = 0.5 + r*off, cy = 0.5 - r*off
    let h = len/2
    c.setStrokeColor(i == 1 ? cursor : paper); c.setLineWidth(stroke)
    c.move(to:p(cx - r*h, cy - r*h)); c.addLine(to:p(cx + r*h, cy + r*h)); c.strokePath()
}

let dst = CGImageDestinationCreateWithURL(URL(fileURLWithPath:CommandLine.arguments[1]) as CFURL,"public.png" as CFString,1,nil)!
CGImageDestinationAddImage(dst,c.makeImage()!,nil)
precondition(CGImageDestinationFinalize(dst))
