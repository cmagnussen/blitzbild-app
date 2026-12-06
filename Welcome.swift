import SwiftUI

struct WelcomeView: View {
    let choose: () -> Void
    @Environment(\.accessibilityReduceMotion) private var reducedMotion
    @State private var visible = 0
    @State private var ring = 0.0

    private var contactMark: some View {
        ZStack {
            VStack(spacing: 3) {
                ForEach(0..<2) { row in
                    HStack(spacing: 3) {
                        ForEach(0..<3) { column in
                            let index = row * 3 + column
                            Rectangle()
                                .fill(LinearGradient(
                                    colors: [.primary.opacity(0.06), .primary.opacity(index == 1 ? 0.23 : 0.14), .primary.opacity(0.04)],
                                    startPoint: index.isMultiple(of: 2) ? .topLeading : .bottomLeading,
                                    endPoint: .trailing))
                                .overlay(Rectangle().strokeBorder(.primary.opacity(0.14), lineWidth: 0.5))
                                .frame(width: 32, height: 32)
                                .opacity(reducedMotion || index < visible ? 1 : 0)
                        }
                    }
                }
            }
            Canvas { context, size in
                let bounds = CGRect(origin: .zero, size: size).insetBy(dx: 1, dy: 1)
                func point(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
                    CGPoint(x: bounds.minX + x * bounds.width, y: bounds.minY + y * bounds.height)
                }
                var cross = Path()
                cross.move(to: point(0,0)); cross.addLine(to: point(1,1))
                cross.move(to: point(0,1)); cross.addLine(to: point(1,0))
                context.stroke(cross, with: .color(.secondary), lineWidth: 0.9)
                var golden = Path()
                for f in [CGFloat(0.382), 0.618] {
                    golden.move(to: point(f,0)); golden.addLine(to: point(f,1))
                    golden.move(to: point(0,f)); golden.addLine(to: point(1,f))
                }
                context.stroke(golden, with: .color(Color(red: 0.85, green: 0.73, blue: 0.24)), lineWidth: 1)
                context.stroke(Path(roundedRect: bounds, cornerRadius: 3), with: .color(.secondary), lineWidth: 0.9)
            }
            PencilCircle().trim(from: 0, to: reducedMotion ? 1 : ring)
                .stroke(Color(red: 0.88, green: 0.25, blue: 0.19), style: StrokeStyle(lineWidth: 1.8, lineCap: .round))
                .frame(width: 38, height: 37)
                .rotationEffect(.degrees(-8))
                .offset(y: -17.5)
        }.frame(width: 112, height: 76).accessibilityHidden(true)
    }

    var body: some View {
        VStack(spacing:12) {
            contactMark
            Text("Contact Sheet").font(.title.bold())
            Text("Öffne einen Bildordner. Mit den Pfeiltasten sichtest du deine Fotos, mit P wählst du aus und gehst weiter.")
                .multilineTextAlignment(.center).foregroundStyle(.secondary).frame(maxWidth:350)
            Button("Bildordner öffnen …",action:choose).buttonStyle(.borderedProminent)
        }.padding().task(id:reducedMotion) {
            if reducedMotion { visible=6;ring=1;return }
            visible=0;ring=0
            do {
                for count in 1...6 {
                    withAnimation(.easeOut(duration:0.24)) { visible=count }
                    try await Task.sleep(for:.milliseconds(80))
                }
                try await Task.sleep(for:.milliseconds(480))
                withAnimation(.easeInOut(duration:0.58)) { ring=1 }
            } catch { return }
        }
    }
}
