import AppKit
import ImageIO

// Blitzbild app icon: three short diagonal bars, the middle one longer and in
// the yellow of the image cursor, circled in red like the pick on a contact
// sheet. Flat bars with square ends, the same restrained language as the
// Blitztext icon. Drawn at 1024 px on Apple's icon grid (824 px body, 100 px
// margin), mirrored from the web mark (site/components/mark.tsx, 512 grid).
let size = 1024
let c = CGContext(data:nil,width:size,height:size,bitsPerComponent:8,bytesPerRow:0,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!

let body = CGRect(x:100,y:100,width:824,height:824)
let ink = CGColor(srgbRed:0.043, green:0.043, blue:0.043, alpha:1)
let ink2 = CGColor(srgbRed:0.090, green:0.090, blue:0.094, alpha:1)
let paper = CGColor(srgbRed:0.957, green:0.953, blue:0.937, alpha:1)
let cursor = CGColor(srgbRed:1.0, green:0.81, blue:0.12, alpha:1)
let pencil = CGColor(srgbRed:0.878, green:0.251, blue:0.184, alpha:1)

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

// Geometry on the 512 grid of the web mark (y down), mapped into the body.
let s = body.width
func q(_ x:CGFloat,_ y:CGFloat) -> CGPoint { CGPoint(x:body.minX + x/512*s, y:body.maxY - y/512*s) }
func u(_ v:CGFloat) -> CGFloat { v/512*s }

// Three bars rising to the right, the middle one longer and in cursor yellow.
let gap:CGFloat = 24*2.1
let lengths:[CGFloat] = [0.15,0.26,0.15]
let r = 1/CGFloat(2).squareRoot()
c.setLineWidth(u(26)); c.setLineCap(.butt)
for (i,len) in lengths.enumerated() {
    let off = CGFloat(i-1)*gap
    let cx = 256 + r*off, cy = 256 + r*off
    let h = len*512/2
    c.setStrokeColor(i == 1 ? cursor : paper)
    c.move(to:q(cx - r*h, cy + r*h)); c.addLine(to:q(cx + r*h, cy - r*h)); c.strokePath()
}

// The grease-pencil loop: a little more than one turn, drifting outward so the ends overlap.
let rx:CGFloat = 124, ry:CGFloat = 104, tilt = -15*CGFloat.pi/180, start = -60*CGFloat.pi/180, turns:CGFloat = 1.08, grow:CGFloat = 0.1
c.setStrokeColor(pencil); c.setLineWidth(u(16)); c.setLineCap(.round); c.setLineJoin(.round)
for i in 0...120 {
    let f = CGFloat(i)/120, t = start + 2*CGFloat.pi*turns*f, k = 1 - grow/2 + grow*f
    let x = rx*k*cos(t), y = ry*k*sin(t)
    let pt = q(256 + x*cos(tilt) - y*sin(tilt), 256 + x*sin(tilt) + y*cos(tilt))
    if i == 0 { c.move(to:pt) } else { c.addLine(to:pt) }
}
c.strokePath()

let dst = CGImageDestinationCreateWithURL(URL(fileURLWithPath:CommandLine.arguments[1]) as CFURL,"public.png" as CFString,1,nil)!
CGImageDestinationAddImage(dst,c.makeImage()!,nil)
precondition(CGImageDestinationFinalize(dst))
