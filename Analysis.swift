import AppKit
import Vision
import ImageIO

func preview(_ url: URL, pixels: Int) -> CGImage? {
    guard let source = CGImageSourceCreateWithURL(url as CFURL, [kCGImageSourceShouldCache: false] as CFDictionary) else { return nil }
    return CGImageSourceCreateThumbnailAtIndex(source, 0, [
        kCGImageSourceCreateThumbnailFromImageAlways: true,
        kCGImageSourceCreateThumbnailWithTransform: true,
        kCGImageSourceThumbnailMaxPixelSize: pixels
    ] as CFDictionary)
}
struct Metrics: Codable { let golden: Double; let diagonal: Double; var aesthetic: Double? = nil }
// --- Geometrie
let phi = 0.381966
struct Seg { let a: CGPoint; let b: CGPoint }
func goldenLines(_ w: Double, _ h: Double) -> [Seg] {
    [phi, 1 - phi].flatMap { f in [Seg(a: CGPoint(x: w * f, y: 0), b: CGPoint(x: w * f, y: h)),
                                   Seg(a: CGPoint(x: 0, y: h * f), b: CGPoint(x: w, y: h * f))] }
}
func harmonicLines(_ w: Double, _ h: Double) -> [Seg] {
    func recip(_ cx: Double, _ cy: Double) -> Seg {
        let dx = (cx == 0 ? 1 : -1) * h, dy = (cy == 0 ? 1 : -1) * w
        let t = min(abs(w / dx), abs(h / dy))
        return Seg(a: CGPoint(x: cx, y: cy), b: CGPoint(x: cx + dx * t, y: cy + dy * t))
    }
    return [Seg(a: .zero, b: CGPoint(x: w, y: h)), Seg(a: CGPoint(x: w, y: 0), b: CGPoint(x: 0, y: h)),
            recip(0, 0), recip(w, 0), recip(0, h), recip(w, h)]
}
func distToSeg(_ p: CGPoint, _ s: Seg) -> Double {
    let vx = s.b.x - s.a.x, vy = s.b.y - s.a.y, wx = p.x - s.a.x, wy = p.y - s.a.y
    let t = max(0, min(1, (vx * wx + vy * wy) / (vx * vx + vy * vy)))
    return hypot(p.x - (s.a.x + t * vx), p.y - (s.a.y + t * vy))
}

// Graustufen-Kantenbild (Sobel) auf 320 px Kantenlänge
func edgeMap(_ cg: CGImage) -> (w: Int, h: Int, e: [Double]) {
    let s = 320.0 / Double(max(cg.width, cg.height))
    let w = max(8, Int(Double(cg.width) * s)), h = max(8, Int(Double(cg.height) * s))
    var px = [UInt8](repeating: 0, count: w * h)
    let ctx = CGContext(data: &px, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w,
                        space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue)!
    ctx.interpolationQuality = .medium
    ctx.draw(cg, in: CGRect(x: 0, y: 0, width: w, height: h))
    var e = [Double](repeating: 0, count: w * h)
    for y in 1..<(h - 1) { for x in 1..<(w - 1) {
        func g(_ dx: Int, _ dy: Int) -> Double { Double(px[(y + dy) * w + x + dx]) }
        let gx = -g(-1, -1) - 2 * g(-1, 0) - g(-1, 1) + g(1, -1) + 2 * g(1, 0) + g(1, 1)
        let gy = -g(-1, -1) - 2 * g(0, -1) - g(1, -1) + g(-1, 1) + 2 * g(0, 1) + g(1, 1)
        e[y * w + x] = hypot(gx, gy)
    } }
    return (w, h, e)
}
// Wie stark sind die Kanten entlang einer Linie im Vergleich zum Bilddurchschnitt? (±2 px Toleranz)
func lineStrength(_ m: (w: Int, h: Int, e: [Double]), _ s: Seg, _ mean: Double) -> Double {
    let n = 240; var sum = 0.0
    for i in 0..<n {
        let t = Double(i) / Double(n - 1)
        let x = Int((s.a.x + (s.b.x - s.a.x) * t).rounded()), y = Int((s.a.y + (s.b.y - s.a.y) * t).rounded())
        var best = 0.0
        for dy in -2...2 { for dx in -2...2 {
            let xx = x + dx, yy = y + dy
            if xx > 0, yy > 0, xx < m.w - 1, yy < m.h - 1 { best = max(best, m.e[yy * m.w + xx]) }
        } }
        sum += best
    }
    return (sum / Double(n)) / max(mean, 1)
}

func measure(_ cg: CGImage) throws -> Metrics {
        // Motive: Gesichter, Menschen, auffälligste Bildteile (normierte Mittelpunkte, Gewicht)
        let sal = VNGenerateAttentionBasedSaliencyImageRequest(), faces = VNDetectFaceRectanglesRequest(), humans = VNDetectHumanRectanglesRequest()
        try VNImageRequestHandler(cgImage: cg).perform([sal, faces, humans])
        var pts: [(CGPoint, Double)] = []
        for f in faces.results ?? [] { pts.append((CGPoint(x: f.boundingBox.midX, y: f.boundingBox.midY), 1.0)) }
        for hu in humans.results ?? [] { pts.append((CGPoint(x: hu.boundingBox.midX, y: hu.boundingBox.midY), 0.6)) }
        if let s = sal.results?.first as? VNSaliencyImageObservation {
            for o in s.salientObjects ?? [] { pts.append((CGPoint(x: o.boundingBox.midX, y: o.boundingBox.midY), 0.8)) }
        }
        let m = edgeMap(cg), W = Double(m.w), H = Double(m.h)
        // Bezug: 80. Perzentil der Kantenstärke statt Mittelwert, damit dunkle Bilder mit wenigen harten Kanten nicht bevorzugt werden
        let sortedE = m.e.sorted(), mean = sortedE[Int(Double(sortedE.count) * 0.8)]
        // Kanten entlang der Linien
        let gl = goldenLines(W, H).map { lineStrength(m, $0, mean) }.sorted(by: >)
        let dl = harmonicLines(W, H).map { lineStrength(m, $0, mean) }.sorted(by: >)
        let gEdge = (gl[0] + gl[1]) / 2, dEdge = (dl[0] + dl[1]) / 2
        // Motive auf den Linien (Abstand relativ zur kurzen Bildseite)
        let short = min(W, H), sigma = 0.06 * short
        func near(_ lines: [Seg], _ extra: [CGPoint] = []) -> Double {
            guard !pts.isEmpty else { return 0.25 }
            var s = 0.0, wsum = 0.0
            for (p, wgt) in pts {
                let q = CGPoint(x: p.x * W, y: p.y * H)
                var d = lines.map { distToSeg(q, $0) }.min() ?? short
                for e in extra { d = min(d, hypot(q.x - e.x, q.y - e.y) * 0.7) }   // Schnittpunkte zählen stärker
                s += wgt * exp(-(d * d) / (2 * sigma * sigma)); wsum += wgt
            }
            return s / wsum
        }
        let powerPts = [phi, 1 - phi].flatMap { fx in [phi, 1 - phi].map { fy in CGPoint(x: W * fx, y: H * fy) } }
        let gMot = near(goldenLines(W, H), powerPts), dMot = near(harmonicLines(W, H))
    var aesthetic: Double?
    if #available(macOS 15, *) {
        let request=VNCalculateImageAestheticsScoresRequest()
        if (try? VNImageRequestHandler(cgImage:cg).perform([request])) != nil {
            aesthetic=request.results?.first.map { Double($0.overallScore) }
        }
    }
    return Metrics(golden: 0.5 * gEdge + 1.25 * gMot, diagonal: 0.5 * dEdge + 1.25 * dMot,aesthetic:aesthetic)
}
