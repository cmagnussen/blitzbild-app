import SwiftUI

struct WelcomeView:View {
    let choose:()->Void
    @Environment(\.accessibilityReduceMotion) private var reducedMotion
    @State private var revealed=false
    var body:some View {
        VStack(spacing:12) {
            Canvas { context,size in
                let bounds=CGRect(origin:.zero,size:size).insetBy(dx:2,dy:2)
                context.stroke(Path(roundedRect:bounds,cornerRadius:4),with:.color(.secondary),lineWidth:1)
                func line(_ x:CGFloat,_ y:CGFloat,_ u:CGFloat,_ v:CGFloat)->Path {
                    var path=Path()
                    path.move(to:CGPoint(x:bounds.minX+x*bounds.width,y:bounds.minY+y*bounds.height))
                    path.addLine(to:CGPoint(x:bounds.minX+u*bounds.width,y:bounds.minY+v*bounds.height))
                    return path
                }
                for t in [CGFloat(0.382),0.618] {
                    context.stroke(line(t,0,t,1),with:.color(.yellow.opacity(0.8)),lineWidth:1.5)
                    context.stroke(line(0,t,1,t),with:.color(.yellow.opacity(0.8)),lineWidth:1.5)
                }
                context.stroke(line(0,0,1,1),with:.color(.secondary),lineWidth:1)
                context.stroke(line(0,1,1,0),with:.color(.secondary),lineWidth:1)
            }.frame(width:100,height:65).opacity(reducedMotion || revealed ? 1 : 0).accessibilityHidden(true)
            Text("Contact Sheet").font(.title.bold())
            Text("Öffne einen Bildordner. Mit den Pfeiltasten sichtest du deine Fotos, mit P wählst du aus und gehst weiter.")
                .multilineTextAlignment(.center).foregroundStyle(.secondary).frame(maxWidth:350)
            Button("Bildordner öffnen …",action:choose).buttonStyle(.borderedProminent)
        }.padding().onAppear { withAnimation(reducedMotion ? nil : .easeOut(duration:0.45)) { revealed=true } }
    }
}
