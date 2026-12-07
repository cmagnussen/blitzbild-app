import SwiftUI

private enum PreviewMemory {
    static let images: NSCache<NSString, CGImage> = {
        let c=NSCache<NSString,CGImage>(); c.totalCostLimit=128*1024*1024; return c
    }()
    static func key(_ url:URL,_ pixels:Int)->NSString {
        let v=try? url.resourceValues(forKeys:[.contentModificationDateKey,.fileSizeKey])
        return "\(url.path)|\(v?.contentModificationDate?.timeIntervalSince1970 ?? 0)|\(v?.fileSize ?? -1)|\(pixels)" as NSString
    }
}
enum Guide: String, CaseIterable { case off = "Aus", gold = "Goldener Schnitt", diag = "Diagonalen", both = "Beides" }
struct Photograph: View {
    let url: URL
    let pixels: Int
    let guide: Guide
    let turns: Int
    var zoom: Double = 1
    @State private var bitmap: CGImage?
    @State private var failed = false
    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.black
                if let bitmap {
                    let sideways = turns % 2 != 0
                    let scale = min(geo.size.width / CGFloat(sideways ? bitmap.height : bitmap.width), geo.size.height / CGFloat(sideways ? bitmap.width : bitmap.height)) * zoom
                    ScrollView([.vertical, .horizontal], showsIndicators: zoom > 1) {
                    Image(decorative: bitmap, scale: 1)
                        .resizable()
                        .overlay {
                            Canvas { context, size in
                                func draw(_ segments: [Seg], _ color: Color) {
                                    var path = Path()
                                    for seg in segments { path.move(to: seg.a); path.addLine(to: seg.b) }
                                    context.stroke(path, with: .color(color), lineWidth: 1.3)
                                }
                                if guide == .diag || guide == .both { draw(harmonicLines(size.width,size.height), .white.opacity(0.82)) }
                                if guide == .gold || guide == .both { draw(goldenLines(size.width,size.height), .yellow) }
                            }
                        }
                        .frame(width: CGFloat(bitmap.width)*scale, height: CGFloat(bitmap.height)*scale)
                        .rotationEffect(.degrees(Double(turns)*90))
                        .frame(width:max(geo.size.width,CGFloat(sideways ? bitmap.height : bitmap.width)*scale),height:max(geo.size.height,CGFloat(sideways ? bitmap.width : bitmap.height)*scale))
                    }.scrollDisabled(zoom == 1)
                } else if failed { Image(systemName: "photo.badge.exclamationmark").foregroundStyle(.white) }
            }
        }.task(id: "\(url.path)|\(pixels)") {
            let key=PreviewMemory.key(url,pixels)
            if let cached=PreviewMemory.images.object(forKey:key) { bitmap=cached; failed=false; return }
            bitmap = pixels>800 ? PreviewMemory.images.object(forKey:PreviewMemory.key(url,800)) : nil
            failed = false
            let value = await Task.detached(priority: .utility) { preview(url,pixels: pixels) }.value
            if let value { PreviewMemory.images.setObject(value,forKey:key,cost:value.bytesPerRow*value.height) }; if !Task.isCancelled { if let value { bitmap=value }; failed = bitmap == nil }
        }
    }
}

private let cursorYellow = Color(red: 1, green: 0.81, blue: 0.12)
private let selectionRed = Color(red:0.84,green:0.31,blue:0.24)
struct PencilCircle: Shape {
    func path(in r: CGRect) -> Path {
        func p(_ x: CGFloat,_ y: CGFloat) -> CGPoint { CGPoint(x:r.width*x,y:r.height*y) }
        var path=Path()
        path.move(to:p(0.82,0.10))
        path.addCurve(to:p(0.03,0.48),control1:p(0.53,-0.05),control2:p(0.08,0.01))
        path.addCurve(to:p(0.52,0.96),control1:p(-0.02,0.80),control2:p(0.18,0.98))
        path.addCurve(to:p(0.97,0.48),control1:p(0.83,0.96),control2:p(0.97,0.77))
        path.addCurve(to:p(0.75,0.07),control1:p(0.99,0.28),control2:p(0.87,0.12))
        return path
    }
}
enum Order: String, CaseIterable { case local = "Komposition", ai = "KI-Bewertung", name = "Dateiname" }

struct Workspace: View {
    @StateObject private var library = Library()
    @StateObject private var reviews = Reviews()
    @AppStorage("tileWidth") private var tileWidth = 205.0
    @State private var guide = Guide.off
    @State private var order = Order.local
    @State private var selection = false
    @State private var detail: URL?
    @State private var gridWidth:CGFloat=920
    @State private var stationaryPointer:NSPoint?
    @State private var hovered: URL?
    @State private var rotations = [URL:Int]()
    @State private var zoom = 1.0
    @State private var comparing = false
    @State private var online = false
    @State private var provider=Provider.openAI
    @State private var pending: Provider?
    @State private var scope="Auswahl"
    @State private var requested = [URL]()
    private var confirming: Bool { pending != nil || bookPanel || variantPanel }
    @State private var variants=[URL]()
    @State private var bookPanel=false
    @State private var variantPanel=false
    @State private var exporting = false
    @State private var queued:SheetCommand?
    @State private var help = false
    @FocusState private var focused: Bool
    @State private var ordered = [URL]()
    @State private var bookOrder = true
    @State private var cursor: URL?
    @State private var inverted = false
    var manualSequence: Bool { selection && bookOrder }
    var items: [URL] {
        if manualSequence { return library.picks }
        if selection { return ordered.filter { library.pickPositions[$0] != nil } }
        return ordered
    }
    func selectOrder(_ choice: Order) {
        if choice == .ai && (!online || reviews.values.isEmpty) { begin(provider); return }
        bookOrder=false
        if choice == .local && !library.useVision { setLocal(true); return }
        order=choice; sortFiles()
    }
    func sortFiles() {
        let files=library.visibleFiles
        guard order != .name else { ordered=files; return }
        // catalog() already established natural filename order; keep it for ties.
        ordered=files.enumerated().sorted {
            let a=score($0.element) ?? -1, b=score($1.element) ?? -1
            return a == b ? $0.offset < $1.offset : a>b
        }.map(\.element)
    }
    func score(_ u: URL) -> Int? { order == .ai ? reviews.values[u]?.score : library.scores[u.lastPathComponent] }
    func open(_ url: URL) {
        variants=[]; comparing=false; reviews.load([]); ordered=[]; cursor=nil; detail=nil; hovered=nil; selection=false; rotations=[:]; order = .local
        online=false; library.open(url); order=library.useVision ? .local : .name
        focused=true
    }
    func choose() {
        let p=NSOpenPanel(); p.canChooseFiles=false; p.canChooseDirectories=true
        p.prompt="Bildordner öffnen"
        if p.runModal() == .OK, let u=p.url { UserDefaults.standard.set(u.path,forKey:"lastImageFolder"); open(u) }
    }
    func export() {
        guard !exporting, !library.picks.isEmpty, let source=library.folder else { return }
        let photos=library.picks, best=library.best, bookID=library.bookID
        exporting=true
        Task {
            defer { exporting=false }
            do {
                let destination=try await Task.detached {
                    var n=1
                    while true {
                        let name=n==1 ? "Fotobuch-Auswahl" : "Fotobuch-Auswahl (\(n))"
                        let u=source.appendingPathComponent(name,isDirectory:true)
                        if !FileManager.default.fileExists(atPath:u.path) {
                            do { try copySelection(photos,to:u,best:best); return u }
                            catch let e as NSError where e.domain==NSCocoaErrorDomain && e.code==NSFileWriteFileExistsError { }
                        }
                        n+=1
                    }
                }.value
                library.rememberExport(destination,from:source,bookID:bookID)
                NSWorkspace.shared.open(destination)
            } catch { library.error=error.localizedDescription }
        }
    }
    func pinCursor(_ u:URL?) {
        hovered=nil; stationaryPointer=NSEvent.mouseLocation; cursor=u
    }
    func inspect(_ u: URL?) {
        pinCursor(u ?? detail); if u==nil { comparing=false }; zoom=1; detail=u; focused=true
    }
    var columns:Int { max(1,Int((max(gridWidth-32,0)+12)/(CGFloat(tileWidth)+12))) }
    func navigate(_ key: KeyEquivalent,_ u:URL) {
        let all=items
        guard let i=all.firstIndex(of:u) else { return }
        let next:Int
        switch key {
        case .downArrow: guard (i/columns+1)*columns<all.count else { return }; next=min(i+columns,all.count-1)
        case .upArrow: guard i>=columns else { return }; next=i-columns
        case .leftArrow: next=i-1
        default: next=i+1
        }
        guard all.indices.contains(next) else { return }
        if detail != nil { inspect(all[next]) } else { pinCursor(all[next]) }
    }
    func discard(_ u:URL) {
        let all=items
        guard let i=all.firstIndex(of:u) else { return }
        if reviews.running { reviews.stop() }
        library.reject(u); sortFiles()
        let next=items.isEmpty ? nil : items[min(i,items.count-1)]
        if detail != nil { inspect(next) }; pinCursor(next); focused=true
    }
    func gold() {
        switch guide { case .diag: guide = .both; case .both: guide = .diag; case .gold: guide = .off; case .off: guide = .gold }
    }
    func diagonal() {
        switch guide { case .gold: guide = .both; case .both: guide = .gold; case .diag: guide = .off; case .off: guide = .diag }
    }
    func step(_ delta: Int) {
        let all=items
        guard let u=detail, let i=all.firstIndex(of:u),all.indices.contains(i+delta) else { return }
        inspect(all[i+delta])
    }
    func toggle(_ u: URL) {
        let all=items
        library.toggle(u)
        if selection && !(library.pickPositions[u] != nil) {
            if detail == u, let i=all.firstIndex(of:u) { inspect(library.picks.isEmpty ? nil : library.picks[min(i,library.picks.count-1)]) }
            if hovered == u { hovered=nil }
        }
    }
    func rotate(_ u: URL) { rotations[u]=((rotations[u] ?? 0)+1)%4 }
    func adjust(_ d: Double) {
        if detail != nil { zoom=min(4,max(1,zoom+d*0.5)) }
        else { tileWidth=min(380,max(100,tileWidth+d*25)) }
    }
    func move(_ u: URL,_ d: Int) {
        guard let i=library.picks.firstIndex(of:u),library.picks.indices.contains(i+d) else { return }
        library.picks.swapAt(i,i+d); library.save()
    }
    func enabled(_ cmd:SheetCommand)->Bool {
        switch cmd {
        case .book: return library.folder != nil
        case .markVariant: return target.map { !library.protectedNames.contains($0.lastPathComponent) } ?? false
        case .compareVariants: return library.allowed(variants).count >= 2
        case .pick,.pickNext,.best,.discard,.protect,.preview,.rotate,.left,.right,.up,.down: return target != nil
        case .compare: return target != nil && library.best != nil && target != library.best
        case .restore: return !library.rejected.isEmpty
        case .export: return !library.picks.isEmpty && !exporting
        case .finder: return library.exportFolder != nil
        case .manual,.vision,.openAI,.lm,.claude: return library.folder != nil && !reviews.running
        case .rank,.name,.selection,.allPhotos,.pickedPhotos: return library.folder != nil
        default: return true
        }
    }
    func run(_ cmd:SheetCommand) {
        guard enabled(cmd) else { return }
        let u=target
        switch cmd {
        case .book: bookPanel=true
        case .compareVariants: variantPanel=true
        case .markVariant:
            if let u {
                if variants.contains(u) { variants.removeAll { $0==u } }
                else { variants.append(u) }
            }
        case .preview: inspect(detail == nil ? u : nil)
        case .left,.right,.up,.down:
            if let u { navigate(cmd == .left ? .leftArrow : cmd == .right ? .rightArrow : cmd == .up ? .upArrow : .downArrow,u) }
        case .folder: choose()
        case .manual: setLocal(false)
        case .vision: setLocal(true)
        case .lm: begin(.local)
        case .openAI: begin(.openAI)
        case .claude: begin(.claude)
        case .name: selectOrder(.name)
        case .rank: selectOrder(online ? .ai : .local)
        case .golden: gold()
        case .diagonal: diagonal()
        case .invert: inverted.toggle()
        case .discard: if let u { discard(u) }
        case .restore: if let u=library.restoreLast() { sortFiles(); if !selection { pinCursor(u) } }
        case .export: export()
        case .finder: if let u=library.exportFolder { NSWorkspace.shared.open(u) }
        case .selection: showSelection(!selection)
        case .allPhotos: showSelection(false)
        case .pickedPhotos: showSelection(true)
        case .compare: if let u { inspect(u); comparing.toggle() }
        case .protect: if let u { toggleProtection(u) }
        case .best: if let u { library.bestShot(u) }
        case .pick: if let u { toggle(u) }
        case .pickNext:
            if let u {
                if library.pickPositions[u] == nil { library.toggle(u) }
                navigate(.rightArrow,u)
            }
        case .rotate: if let u { rotate(u) }
        case .enlarge: adjust(1)
        case .reduce: adjust(-1)
        }
    }
    func showSelection(_ picksOnly:Bool) {
        let previous=target
        if detail != nil { inspect(nil) }
        selection=picksOnly
        bookOrder=true
        pinCursor(previous.flatMap { items.contains($0) ? $0 : nil } ?? items.first)
        focused=true
    }
    func openCommands() {
        guard !confirming else { return }
        pinCursor(target); help=true
    }
    func handle(_ key: KeyPress) -> KeyPress.Result {
        guard key.modifiers.intersection([.command,.control,.option]).isEmpty, !confirming, !help else { return .ignored }
        let cmd:SheetCommand?
        switch key.key {
        case .space: cmd = .preview
        case .escape: guard detail != nil else { return .ignored }; inspect(nil);return .handled
        case .rightArrow: cmd = .right
        case .leftArrow: cmd = .left
        case .upArrow: cmd = .up
        case .downArrow: cmd = .down
        default:
            if key.characters=="?" { openCommands();return .handled }
            cmd=SheetCommand(rawValue:key.characters=="=" ? "+" : key.characters.lowercased())
        }
        guard let cmd, enabled(cmd) else { return .ignored };run(cmd);return .handled
    }
    func setLocal(_ vision: Bool) {
        guard let folder=library.folder else { return }
        reviews.stop(); reviews.load([]); online=false; bookOrder=false; order=vision ? .local : .name
        library.open(folder,vision:vision)
    }
    func toggleProtection(_ u: URL) {
        reviews.stop()
        library.protect(u)
        if online { reviews.load(library.allowed(library.files)) }
    }
    var target: URL? { detail ?? hovered ?? cursor.flatMap { items.contains($0) ? $0 : nil } ?? items.first }
    var scopedFiles: [URL] {
        switch scope {
        case "Ordner": return library.allowed(library.files)
        case "Einzelbild": return library.allowed(target.map { [$0] } ?? [])
        default: return library.allowed(library.picks)
        }
    }
    func begin(_ p: Provider) {
        pending=p
        scope=detail != nil ? "Einzelbild" : (library.picks.isEmpty ? "Ordner" : "Auswahl")

    }
    func tool(_ title:String,_ icon:String,_ cmd:SheetCommand,on:Bool=false,action:@escaping()->Void) -> some View {
        let button = Button(action:action) { HStack(spacing:4) { Label(title,systemImage:on ? "checkmark.circle.fill" : icon);Keycap(key:cmd.key) }.fixedSize() }
            .buttonStyle(.bordered).tint(on ? selectionRed : nil).accessibilityLabel(title).accessibilityValue(on ? "Aktiv" : "")
        if cmd.rawValue.hasPrefix("⌘"), let digit=cmd.rawValue.last {
            return AnyView(button.keyboardShortcut(KeyEquivalent(digit),modifiers:.command))
        }
        return AnyView(button)
    }
    var editingTools: some View {
        HStack(spacing:5) {
            tool("Drehen","rotate.right",.rotate) { if let u=target { rotate(u) } }.disabled(target==nil)
            tool("Kopfüber","arrow.uturn.down",.invert,on:inverted) { inverted.toggle() }
            tool("Diagonalen","line.diagonal",.diagonal,on:guide == .diag || guide == .both,action:diagonal).help("Diagonalen · D")
            tool("Goldener Schnitt","rectangle.split.3x3",.golden,on:guide == .gold || guide == .both,action:gold).help("Goldener Schnitt · G")
            tool("Aussortieren","eye.slash",.discard) { if let u=target { discard(u) } }.disabled(target==nil).help("Aus dem Kontaktbogen nehmen · H")
            if !library.rejected.isEmpty {
                Button { if let u=library.restoreLast() { sortFiles(); if !selection { pinCursor(u) } } } label:{ Image(systemName:"arrow.uturn.backward") }.help("Zuletzt aussortiertes Bild zurückholen · Z")
            }
        }
    }
    var analysisTools: some View {
        HStack(spacing:5) {
            Text("Bewerten mit").font(.caption).foregroundStyle(.secondary)
            tool("Ohne KI","lock",.manual,on:!online && !library.useVision) { setLocal(false) }
            tool("Apple Vision","viewfinder",.vision,on:!online && library.useVision) { setLocal(true) }
            ForEach([Provider.local,.openAI,.claude],id:\.self) { p in
                if p == .openAI { Divider().frame(height:16) }
                tool(p.rawValue,p.icon,p == .local ? .lm : p == .openAI ? .openAI : .claude,on:online && provider==p) { begin(p) }
            }
        }.disabled(library.folder==nil || reviews.running)
    }
    var toolShelf: some View {
        ViewThatFits(in:.horizontal) {
            HStack { editingTools; Divider().frame(height:18); analysisTools; Spacer(minLength:0) }
            VStack(alignment:.leading,spacing:6) { editingTools; analysisTools }
            ScrollView(.horizontal) { VStack(alignment:.leading,spacing:6) { editingTools; analysisTools }.fixedSize() }
        }.controlSize(.small).padding(.horizontal,12).padding(.vertical,6)
    }
    var options: some View {
        HStack(spacing:7) {
            Picker("Reihenfolge",selection:Binding(get:{ manualSequence ? "Buchreihenfolge" : order.rawValue },set:{ value in
                if value=="Buchreihenfolge" { bookOrder=true }
                else if let choice=Order(rawValue:value) { selectOrder(choice) }
            })) {
                if selection { Text("Ranking aus · Buchreihenfolge").tag("Buchreihenfolge") }
                Text("Ranking aus · Dateiname").tag(Order.name.rawValue)
                if library.useVision { Text("KI-Ranking · Apple Vision ↓").tag(Order.local.rawValue) }
                if online { Text(reviews.values.isEmpty ? "KI-Ranking · "+provider.rawValue+" · wartet" : "KI-Ranking · "+provider.rawValue+" ↓").tag(Order.ai.rawValue) }
            }.fixedSize().accessibilityLabel("Angezeigte Reihenfolge")
            SettingsLink { Label("Einstellungen",systemImage:"gearshape") }.help("Einstellungen · API-Schlüssel und Modelle").accessibilityLabel("Einstellungen")
            Button(action:openCommands) { HStack(spacing:4) { Image(systemName:"command");Keycap(key:"⌘K") } }.keyboardShortcut("k").help("Befehle und Tastenkürzel suchen · ⌘K oder ?").accessibilityLabel("Befehle suchen")
        }
    }
    var browserControls: some View {
        HStack(spacing:8) {
            Button(action:choose) { Image(systemName:"folder") }.help("Bildordner öffnen · ⌘O").keyboardShortcut("o")
            Picker("Ansicht",selection:Binding(get:{ selection },set:showSelection)) {
                Text("Alle (\(library.visibleCount))").tag(false)
                Text("Auswahl (\(library.picks.count))").tag(true)
            }.labelsHidden().pickerStyle(.segmented).fixedSize().help("1 Alle Bilder · 2 Auswahl · S wechseln")
        }
    }
    var toolbar: some View {
        ViewThatFits(in:.horizontal) {
            HStack { browserControls; Spacer(minLength:12); options }
            VStack(alignment:.leading,spacing:6) { browserControls; options }
        }.padding(.horizontal,12).padding(.vertical,8)
    }
    func card(_ u: URL, active: Bool) -> some View {
        let picked=(library.pickPositions[u] != nil)
        return VStack(alignment:.leading,spacing:6) {
            ZStack(alignment:.topTrailing) {
                Photograph(url:u,pixels:800,guide:guide,turns:(rotations[u] ?? 0)+(inverted ? 2 : 0))
                    .aspectRatio(1.45,contentMode:.fit).clipShape(RoundedRectangle(cornerRadius:5))
                    .overlay { if library.best==u { PencilCircle().stroke(selectionRed,style:StrokeStyle(lineWidth:3,lineCap:.round)).padding(3).allowsHitTesting(false) } }
                    .contentShape(Rectangle()).onTapGesture { inspect(u) }
                if hovered==u && detail==nil && tileWidth>=155 {
                    VStack { Spacer(); HStack(spacing:5) { Keycap(key:"␣");Text("Vorschau");Keycap(key:"X");Text("Auswahl"); if tileWidth >= 215 { Keycap(key:"P"); Text("Pick & weiter") };Spacer() }
                        .font(.caption2).padding(5).background(.regularMaterial) }.allowsHitTesting(false)
                }
                Button { toggle(u); focused=true } label: {
                    Image(systemName:picked ? "checkmark.circle.fill":"plus.circle.fill")
                        .font(.title3).foregroundStyle(picked ? selectionRed : .white).background(Circle().fill(.black.opacity(0.65)))
                }.buttonStyle(.plain).padding(6).opacity(picked || hovered==u ? 1:0.15)
                    .accessibilityLabel(picked ? "Aus Auswahl entfernen":"Für Fotobuch auswählen")
            }.overlay {
                ZStack {
                    if active {
                        RoundedRectangle(cornerRadius:5).strokeBorder(.black.opacity(0.8),lineWidth:5)
                        RoundedRectangle(cornerRadius:5).strokeBorder(cursorYellow,lineWidth:3)
                    } else if picked {
                        RoundedRectangle(cornerRadius:5).strokeBorder(selectionRed,lineWidth:1.5)
                    }
                }.allowsHitTesting(false)
            }
            HStack(spacing:5) {
                if variants.contains(u) { Image(systemName:"square.stack.fill").foregroundStyle(cursorYellow).accessibilityLabel("Vergleichsvariante") }
                if library.best==u { Image(systemName:"scope").foregroundStyle(selectionRed).accessibilityLabel("Best Shot") }
                if library.protectedNames.contains(u.lastPathComponent) { Image(systemName:"lock.fill").accessibilityLabel("Ohne KI") }
                if selection,let i=library.pickPositions[u] { Text(String(format: "%02d", i+1)).font(.system(.caption, design: .monospaced).weight(.medium)).foregroundStyle(selectionRed) }
                Text(u.deletingPathExtension().lastPathComponent).fontWeight(active ? .bold : .regular).accessibilityValue(active ? "Bildcursor" : "").lineLimit(1).truncationMode(.middle)
                Spacer(minLength:0)
                if let s=score(u), order != .name && !manualSequence { Text("\(s)").monospacedDigit().foregroundStyle(.secondary) }
            }.font(.caption).contentShape(Rectangle()).onTapGesture { cursor=u; focused=true }
        }.onContinuousHover { phase in
            if case .active = phase, detail==nil, stationaryPointer != NSEvent.mouseLocation, hovered != u { hovered=u; cursor=u; if detail==nil && !confirming && !help { focused=true } }
        }.onHover { inside in
            if inside && detail==nil && stationaryPointer != NSEvent.mouseLocation { cursor=u; hovered=u; if detail==nil && !confirming && !help { focused=true } } else if hovered==u { hovered=nil }
        }.help("Leertaste · Großansicht    X · Auswahl    B · Best Shot    R · Ansicht drehen")
        .contextMenu {
            Button(variants.contains(u) ? "Vergleichsmarke lösen · M":"Für Vergleich markieren · M") { pinCursor(u);run(.markVariant) }.disabled(library.protectedNames.contains(u.lastPathComponent))
            Button(library.best==u ? "Best Shot aufheben":"Als Best Shot markieren") { library.bestShot(u) }
            Button(library.protectedNames.contains(u.lastPathComponent) ? "KI-Sperre aufheben":"Dieses Bild für KI sperren") { toggleProtection(u) }
            Button("Großansicht") { inspect(u) }
            Button("Aussortieren") { discard(u) }
            Button(picked ? "Entfernen":"Auswählen") { toggle(u) }
            Button("Ansicht drehen") { rotate(u) }
            if manualSequence {
                Button("Im Fotobuch nach vorn") { move(u,-1) }.disabled(library.picks.first==u)
                Button("Im Fotobuch nach hinten") { move(u,1) }.disabled(library.picks.last==u)
            }
        }
    }
    var grid: some View {
        let activeURL = target
        return ScrollViewReader { reader in
        ScrollView {
            LazyVGrid(columns:Array(repeating:GridItem(.flexible(),spacing:12),count:columns),spacing:16) {
                ForEach(items,id:\.self) { u in
                    if manualSequence {
                        card(u,active:u == activeURL).draggable(u.path).dropDestination(for:String.self) { paths,_ in
                            guard paths.count == 1, let from=library.picks.firstIndex(where:{ $0.path == paths[0] }),
                                  let to=library.picks.firstIndex(of:u), from != to else { return false }
                            let moved=library.picks.remove(at:from)
                            library.picks.insert(moved,at:to); library.save(); return true
                        }.id(u)
                    } else { card(u,active:u == activeURL).id(u) }
                }
            }.padding(16)
        }.background(GeometryReader { geo in Color.clear.onAppear { gridWidth=geo.size.width }.onChange(of:geo.size.width) { _,w in gridWidth=w } })
        .onChange(of:cursor) { _,u in if hovered == nil, let u { reader.scrollTo(u) } }
        .onChange(of:detail) { _,u in if u==nil,let cursor { reader.scrollTo(cursor) } }
        }.overlay {
            if library.folder == nil {
                WelcomeView(choose:choose)
            } else if items.isEmpty {
                ContentUnavailableView {
                    Label(selection ? "Deine Fotobuchauswahl" : "Bildordner öffnen",systemImage:selection ? "book.closed":"camera.viewfinder")
                } description: {
                    Text(selection ? "Markiere Bilder im Kontaktbogen mit X." : library.status)
                } actions: {
                    Button(selection ? "Alle Bilder zeigen":"Ordner wählen …") { if selection { selection=false } else { choose() } }
                }
            }
        }
    }
    func inspector(_ u: URL) -> some View {
        VStack(spacing:0) {
            HStack {
                Button { inspect(nil) } label: { Label("Kontaktbogen",systemImage:"chevron.left") }
                Spacer()
                    Button { step(-1) } label:{ Image(systemName:"arrow.left") }.disabled(items.first==u)
                Button { step(1) } label:{ Image(systemName:"arrow.right") }.disabled(items.last==u)
            }.padding(8)
            GeometryReader { geo in
                let split=comparing && library.best != nil && library.best != u
                let layout=geo.size.width>680 ? AnyLayout(HStackLayout(spacing:2)) : AnyLayout(VStackLayout(spacing:2))
                layout {
                    if split, let best=library.best {
                        Photograph(url:best,pixels:2048,guide:guide,turns:(rotations[best] ?? 0)+(inverted ? 2 : 0))
                            .overlay(alignment:.topLeading) { Text("Best Shot").font(.caption.bold()).padding(6).background(.regularMaterial,in:Capsule()).padding(8) }
                    }
                    Photograph(url:u,pixels:zoom>1 ? 4096 : 1600,guide:guide,turns:(rotations[u] ?? 0)+(inverted ? 2 : 0),zoom:zoom).id(u)
                }.clipped()
            }
            HStack {
                VStack(alignment:.leading,spacing:3) {
                    Text(u.lastPathComponent).font(.headline).lineLimit(1).truncationMode(.middle)
                    if online, !library.protectedNames.contains(u.lastPathComponent), let v=reviews.values[u] { Text("\(provider.rawValue) · \(v.score)/100 · \(v.reason)").font(.caption).foregroundStyle(.secondary).lineLimit(3) }
                }
                Spacer()
                if let best=library.best, best != u {
                    Button { comparing.toggle(); zoom=1 } label: { Image(systemName:comparing ? "rectangle":"rectangle.split.2x1") }.help("Mit Best Shot vergleichen").accessibilityLabel("Mit Best Shot vergleichen")
                }
                Button { library.bestShot(u) } label:{ HStack(spacing:4) { Label("Best Shot",systemImage:library.best==u ? "checkmark.circle.fill":"circle");Keycap(key:"B") } }.tint(library.best==u ? selectionRed : nil).help("Ein Best Shot pro Ordner · B")
                Button { toggleProtection(u) } label:{ Image(systemName:library.protectedNames.contains(u.lastPathComponent) ? "lock.fill":"lock.open") }.help(library.protectedNames.contains(u.lastPathComponent) ? "KI-Sperre aufheben" : "Dieses Bild für KI sperren").accessibilityLabel(library.protectedNames.contains(u.lastPathComponent) ? "KI gesperrt" : "KI für dieses Bild sperren")
                Button { toggle(u) } label:{ HStack(spacing:4) { Label((library.pickPositions[u] != nil) ? "Ausgewählt":"Auswählen",systemImage:(library.pickPositions[u] != nil) ? "checkmark":"plus");Keycap(key:"X") } }
            }.padding(12)
        }
    }
    var footer: some View {
        HStack {
            if library.busy && !library.useVision { ProgressView().controlSize(.small) }
            if order == .ai { Text("\(provider == .local ? "Lokal" : "Cloud") · \(provider.rawValue) · \(reviews.values.count) bewertet").lineLimit(1) }
            else { Text(library.useVision ? "Apple Vision · "+library.status : "Lokal · ohne KI").lineLimit(1) }
            Spacer(minLength:4)
            Button { adjust(-1) } label:{ Image(systemName:"minus.magnifyingglass") }.help("Verkleinern · −")
            if detail==nil {
                Slider(value:$tileWidth,in:100...380).frame(width:68).accessibilityLabel("Vorschaugröße")
            } else { Text("\(Int(zoom*100)) %").monospacedDigit() }
            Button { adjust(1) } label:{ Image(systemName:"plus.magnifyingglass") }.help("Vergrößern · +")
            Divider().frame(height:14)
            Button(action:export) { HStack(spacing:4) { Label(exporting ? "Kopiert …":"Auswahl in neuen Ordner",systemImage:"folder.badge.plus");Keycap(key:"E") } }.help("Originale in neuen Fotobuch-Ordner kopieren und öffnen · E")
                .disabled(library.picks.isEmpty || exporting)
            if let u=library.exportFolder { Button { NSWorkspace.shared.open(u) } label:{ Image(systemName:"folder") }.accessibilityLabel("Auswahlordner öffnen").help("Letzten Auswahlordner öffnen · F") }
        }.buttonStyle(.borderless).font(.caption).padding(.horizontal,14).padding(.vertical,9)
    }
    var bookTools:some View {
            HStack(spacing:12) {
                Button { bookPanel=true } label:{ HStack { Image(systemName:"book.closed");Text(library.book?.name ?? "Buchziel").lineLimit(1);Keycap(key:"J") } }.help("Buchziel bearbeiten · J")
                if let goal=library.book?.goal, !goal.isEmpty { Text(goal).font(.caption).foregroundStyle(.secondary).lineLimit(1) }
                Spacer(minLength:0)
                Button { run(.markVariant) } label:{ HStack { Image(systemName:"square.stack");Text("Markieren");Keycap(key:"M") } }.disabled(!enabled(.markVariant))
                Button { run(.compareVariants) } label:{ HStack { Text("Vergleichen (\(variants.count))");Keycap(key:"C") } }.disabled(!enabled(.compareVariants))
            }.font(.callout).buttonStyle(.borderless).padding(.horizontal,16).padding(.vertical,6).disabled(library.folder==nil)
    }
    var workspace: some View {
        VStack(spacing:0) {
            toolbar
            bookTools
            toolShelf; Divider()
            ZStack { grid.opacity(detail==nil ? 1:0).allowsHitTesting(detail==nil).accessibilityHidden(detail != nil); if let u=detail { inspector(u).background(Color(nsColor:.windowBackgroundColor)) } }
            Divider()
            if reviews.running || (library.busy && library.useVision) {
                let batch=reviews.running
                let done=batch ? reviews.processed : library.visionProcessed
                let total=batch ? reviews.total : library.visionTotal
                VStack(alignment:.leading,spacing:4) {
                    HStack {
                        Text(batch ? provider.rawValue : "Apple Vision").fontWeight(.semibold)
                        Text("Bewertet …")
                        if batch { Text(reviews.currentFile).foregroundStyle(.secondary).lineLimit(1).truncationMode(.middle) }
                        Spacer()
                        Text("\(done) von \(total)").monospacedDigit()
                        if batch { Button("Stopp"){reviews.stop()}.buttonStyle(.borderless) }
                    }.font(.caption)
                    ProgressView(value:Double(done),total:Double(max(total,1))).progressViewStyle(.linear).tint(cursorYellow)
                        .accessibilityLabel("KI-Fortschritt").accessibilityValue("\(done) von \(total)")
                }.padding(.horizontal,16).padding(.vertical,7)
            }
            footer
        }.frame(minWidth:430,minHeight:320).focusable().focusEffectDisabled().focused($focused)
        .navigationTitle(library.folder.map { $0.lastPathComponent + " · Contact Sheet" } ?? "Contact Sheet")
        .onKeyPress(phases:.down,action:handle)
        .onChange(of:library.files) { _,files in if online { reviews.load(library.allowed(files)) }; sortFiles() }
        .onChange(of:library.scores) { _,_ in sortFiles() }
        .onChange(of:order) { _,_ in sortFiles() }
        .onChange(of:reviews.values.count) { _,n in if order == .ai { sortFiles() } }
        .onChange(of:library.bookID) { _,_ in variants=[];detail=nil;pinCursor(nil);reviews.load([]);online=false;selection=false;order=library.useVision ? .local : .name }
        .onChange(of:library.rejected) { _,_ in variants=library.allowed(variants) }
        .onChange(of:library.protectedNames) { _,_ in variants=library.allowed(variants) }
    }
    var body:some View {
        workspace
        .sheet(isPresented:$bookPanel,onDismiss:{focused=true}) { BookEditor(library:library) }
        .sheet(isPresented:$variantPanel,onDismiss:{focused=true}) {
            VariantPanel(library:library,photos:library.allowed(variants),accept:{ u in
                if library.pickPositions[u]==nil { library.toggle(u) }
                pinCursor(u); variantPanel=false
            })
        }
        .sheet(item:$pending) { pending in
            VStack(alignment:.leading,spacing:14) {
                Label("Mit "+pending.rawValue+" bewerten",systemImage:pending.icon).font(.title2.bold())
                Text(pending.model).font(.subheadline.monospaced()).foregroundStyle(.secondary)
                Picker("Bilder",selection:$scope) {
                    Text("Einzelbild").tag("Einzelbild"); Text("Auswahl").tag("Auswahl"); Text("Ordner").tag("Ordner")
                }.pickerStyle(.segmented)
                Text(pending == .local ? "Freigegebene Vorschauen werden auf diesem Mac mit LM Studio bewertet." : "Freigegebene Vorschauen werden an "+pending.rawValue+" gesendet. Es gelten die Kosten deines API-Projekts.")
                Text("Freigegebene Bilder: "+String(scopedFiles.count)).font(.headline)
                HStack { Spacer(); Button("Abbrechen") { self.pending=nil }.keyboardShortcut(.cancelAction)
                    Button("Bewertung starten") {
                        requested=scopedFiles; provider=pending; online=true; bookOrder=false; order = .ai
                        reviews.start(requested,provider:provider); sortFiles(); self.pending=nil; focused=true
                    }.keyboardShortcut(.defaultAction).disabled(scopedFiles.isEmpty)
                }
            }.padding(24).frame(width:410)
        }
        .sheet(isPresented:$help,onDismiss:{
            let cmd=queued;queued=nil;focused=true
            if let cmd { Task { @MainActor in await Task.yield();run(cmd) } }
        }) {
            CommandFinder(enabled:enabled,choose:{ cmd in queued=cmd;help=false },close:{ help=false })
        }
        .alert("Contact Sheet",isPresented:Binding(get:{library.error != nil || reviews.message != nil},set:{if !$0 {library.error=nil; reviews.message=nil}})) { Button("OK") {} } message:{ Text(library.error ?? reviews.message ?? "") }
        .onAppear {
            focused=true
            let args=CommandLine.arguments
            if let i=args.firstIndex(of:"--folder"),args.indices.contains(i+1) { open(URL(fileURLWithPath:args[i+1])) }
            else if let path=UserDefaults.standard.string(forKey:"lastImageFolder"), FileManager.default.fileExists(atPath:path) { open(URL(fileURLWithPath:path)) }
        }
    }
}
@main struct Kontaktbogen: App {
    var body: some Scene {
        Window("Contact Sheet",id:"studio") { Workspace() }.defaultSize(width:1120,height:740)
        Settings { ProviderSettings() }
    }
}
