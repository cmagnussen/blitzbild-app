import SwiftUI

// Three exposures of a figure crossing a sunlit arcade. Drawn locally at display scale.
private struct ArcadeFrame: View {
    let index: Int
    var body: some View {
        Canvas { context, size in
            context.scaleBy(x: size.width / 80, y: size.height / 58)
            func rect(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ gray: Double) {
                context.fill(Path(CGRect(x:x,y:y,width:w,height:h)),with:.color(Color(white:gray)))
            }
            func silhouette(_ points: [CGPoint], _ gray: Double) {
                var outline = Path()
                outline.addLines(points)
                outline.closeSubpath()
                context.fill(outline,with:.color(Color(white:gray)))
            }
            rect(0,0,80,58,0.26)
            rect(0,38,80,20,0.49)
            for x in [-12, 19, 50] {
                let opening = CGRect(x:x,y:7,width:26,height:50)
                context.fill(Path(roundedRect:opening,cornerRadius:13),with:.color(Color(white:0.80)))
                rect(CGFloat(x),23,26,15,0.80)
                silhouette([CGPoint(x:x,y:38),CGPoint(x:x+26,y:38),
                            CGPoint(x:x+12,y:58),CGPoint(x:x-14,y:58)],0.67)
                rect(CGFloat(x+26),0,3,38,0.16)
            }
            let x = CGFloat([15,46,62][index])
            context.fill(Path(ellipseIn:CGRect(x:x-2.2,y:23,width:4.5,height:4.9)),with:.color(Color(white:0.11)))
            silhouette([CGPoint(x:x-2,y:28),CGPoint(x:x+2,y:28),CGPoint(x:x+4,y:37),
                        CGPoint(x:x+2,y:38),CGPoint(x:x+5,y:44),CGPoint(x:x+3,y:44),
                        CGPoint(x:x,y:39),CGPoint(x:x-3,y:45),CGPoint(x:x-5,y:45),
                        CGPoint(x:x-2,y:37),CGPoint(x:x-3,y:36)],0.10)
        }
    }
}

struct WelcomeView: View {
    let choose: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reducedMotion
    @State private var visible = 0
    @State private var selected = 0
    @State private var ring = 0.0

    var body: some View {
        VStack(spacing:12) {
            HStack(spacing:5) {
                ForEach(0..<3) { i in
                    ArcadeFrame(index:i)
                        .overlay {
                            if i == 1 {
                                Canvas { context,size in
                                    var guides=Path()
                                    for f in [CGFloat(0.382),0.618] {
                                        guides.move(to:CGPoint(x:size.width*f,y:0))
                                        guides.addLine(to:CGPoint(x:size.width*f,y:size.height))
                                        guides.move(to:CGPoint(x:0,y:size.height*f))
                                        guides.addLine(to:CGPoint(x:size.width,y:size.height*f))
                                    }
                                    guides.move(to:.zero)
                                    guides.addLine(to:CGPoint(x:size.width,y:size.height))
                                    guides.move(to:CGPoint(x:0,y:size.height))
                                    guides.addLine(to:CGPoint(x:size.width,y:0))
                                    context.stroke(guides,with:.color(.yellow.opacity(0.70)),lineWidth:0.7)
                                }.opacity(selected == 1 ? 1-ring : 0)
                            }
                        }
                        .frame(width:76,height:55)
                        .overlay(Rectangle().strokeBorder(selected == i && ring == 0 ? Color.yellow : .clear,lineWidth:1))
                        .opacity(reducedMotion || visible > i ? 1 : 0)
                        .overlay {
                            if i == 1 {
                                PencilCircle().trim(from:0,to:reducedMotion ? 1 : ring)
                                    .stroke(Color(red:0.95,green:0.26,blue:0.18),style:StrokeStyle(lineWidth:2.6,lineCap:.round))
                                    .padding(-5)
                            }
                        }
                }
            }.padding(9).background(Color(white:0.10),in:RoundedRectangle(cornerRadius:4))
                .accessibilityHidden(true)
            Text("Contact Sheet").font(.title.bold())
            Text("Öffne einen Bildordner. Mit den Pfeiltasten sichtest du deine Fotos, mit P wählst du aus und gehst weiter.")
                .multilineTextAlignment(.center).foregroundStyle(.secondary).frame(maxWidth:350)
            Button("Bildordner öffnen …",action:choose).buttonStyle(.borderedProminent)
        }.padding().task(id:reducedMotion) {
            if reducedMotion { visible=3;selected=1;ring=1;return }
            visible=0;selected=0;ring=0
            do {
                for count in 1...3 {
                    withAnimation(.easeOut(duration:0.24)) { visible=count }
                    try await Task.sleep(for:.milliseconds(145))
                }
                withAnimation(.easeInOut(duration:0.18)) { selected=1 }
                try await Task.sleep(for:.milliseconds(480))
                withAnimation(.easeInOut(duration:0.58)) { ring=1 }
            } catch { return }
        }
    }
}
