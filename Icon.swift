import AppKit
import ImageIO
let size = 1024
let c = CGContext(data:nil,width:size,height:size,bitsPerComponent:8,bytesPerRow:0,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
func box(_ x:Int,_ y:Int,_ w:Int,_ h:Int,_ radius:Int,_ color:CGColor) {
    c.setFillColor(color)
    c.addPath(CGPath(roundedRect:CGRect(x:x,y:y,width:w,height:h),cornerWidth:CGFloat(radius),cornerHeight:CGFloat(radius),transform:nil))
    c.fillPath()
}
func circle(_ x:Int,_ y:Int,_ size:Int,_ color:CGColor) {
    c.setFillColor(color); c.fillEllipse(in:CGRect(x:x,y:y,width:size,height:size))
}
func line(_ x:CGFloat,_ y:CGFloat,_ xx:CGFloat,_ yy:CGFloat,_ color:CGColor) {
    c.setStrokeColor(color); c.setLineWidth(6); c.move(to:CGPoint(x:x,y:y)); c.addLine(to:CGPoint(x:xx,y:yy)); c.strokePath()
}
let ink = CGColor(gray:0.105, alpha:1)
let charcoal = CGColor(gray:0.145, alpha:1)
let silver = CGColor(gray:0.68, alpha:1)
let paper = CGColor(srgbRed:0.94, green:0.92, blue:0.86, alpha:1)
let gold = CGColor(srgbRed:0.86, green:0.72, blue:0.45, alpha:1)
let pencil = CGColor(srgbRed:0.84, green:0.31, blue:0.24, alpha:1)
box(60,60,904,904,197,charcoal)
box(137,292,750,430,54,paper)
box(137,625,750,97,30,silver)
box(197,715,105,24,8,paper)
box(185,643,125,56,8,ink)
circle(390,338,326,silver); circle(405,353,296,ink)
circle(454,402,198,charcoal)
// Ein offener Auswahlwinkel wie eine Markierung auf einem Arbeitsabzug.
c.setStrokeColor(pencil); c.setLineWidth(20); c.setLineCap(.round); c.setLineJoin(.round)
c.move(to:CGPoint(x:738,y:259)); c.addLine(to:CGPoint(x:912,y:268))
c.addLine(to:CGPoint(x:906,y:400)); c.strokePath()
c.saveGState(); c.addEllipse(in:CGRect(x:454,y:402,width:198,height:198)); c.clip()
line(454,402,652,600,silver); line(454,600,652,402,silver)
for t in [0.382,0.618] { line(454+t*198,402,454+t*198,600,gold); line(454,402+t*198,652,402+t*198,gold) }
c.restoreGState()
let dst = CGImageDestinationCreateWithURL(URL(fileURLWithPath:CommandLine.arguments[1]) as CFURL,"public.png" as CFString,1,nil)!
CGImageDestinationAddImage(dst,c.makeImage()!,nil)
precondition(CGImageDestinationFinalize(dst))
