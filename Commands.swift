import SwiftUI

enum SheetCommand:String, CaseIterable, Identifiable {
    case preview="space", pick="x", pickNext="p", best="b", discard="h", restore="z", compare="v"
    case left="←", right="→", up="↑", down="↓"
    case rotate="r", invert="u", diagonal="d", golden="g", enlarge="+", reduce="-"
    case allPhotos="1", pickedPhotos="2", selection="s", protect="l", rank="k", name="n"
    case manual="⌘0", vision="⌘1", lm="⌘2", openAI="⌘3", claude="⌘4"
    case book="j", markVariant="m", compareVariants="c"
    case export="e", finder="f", folder="⌘O"
    var id:Self { self }
    var key:String { self == .preview ? "␣" : rawValue.uppercased() }
    var title:String {
        switch self {
        case .preview: return "Vorschau öffnen / schließen"
        case .pick: return "Bild auswählen / entfernen"
        case .pickNext: return "Auswählen und zum nächsten Bild"
        case .best: return "Best Shot markieren / lösen"
        case .discard: return "Bild aussortieren"
        case .restore: return "Zuletzt aussortiertes Bild zurückholen"
        case .compare: return "Mit Best Shot vergleichen"
        case .left: return "Voriges Bild"
        case .right: return "Nächstes Bild"
        case .up: return "Eine Bildreihe nach oben"
        case .down: return "Eine Bildreihe nach unten"
        case .rotate: return "Bild drehen"
        case .invert: return "Kopfüber betrachten"
        case .diagonal: return "Diagonalen einblenden / ausblenden"
        case .golden: return "Goldener Schnitt einblenden / ausblenden"
        case .enlarge: return "Vergrößern"
        case .reduce: return "Verkleinern"
        case .allPhotos: return "Alle Bilder anzeigen"
        case .pickedPhotos: return "Fotobuchauswahl anzeigen"
        case .selection: return "Zwischen Auswahl und allen Bildern wechseln"
        case .protect: return "KI-Sperre umschalten"
        case .rank: return "Nach Ranking sortieren"
        case .name: return "Nach Dateiname sortieren"
        case .manual: return "Ohne KI sichten"
        case .vision: return "Mit Apple Vision bewerten"
        case .lm: return "Mit LM Studio lokal bewerten"
        case .openAI: return "Mit OpenAI bewerten"
        case .claude: return "Mit Claude bewerten"
        case .book: return "Buchziel bearbeiten oder Buch wechseln"
        case .markVariant: return "Variante markieren / lösen"
        case .compareVariants: return "Markierte Varianten fürs Buch vergleichen"
        case .export: return "Auswahl in neuen Ordner exportieren"
        case .finder: return "Auswahlordner im Finder öffnen"
        case .folder: return "Bildordner öffnen"
        }
    }
}

struct Keycap:View {
    let key:String
    var body:some View {
        Text(key).font(.system(size:10,weight:.medium,design:.monospaced))
            .foregroundStyle(.secondary).padding(.horizontal,4).frame(minWidth:16,minHeight:16)
            .background(.secondary.opacity(0.09),in:RoundedRectangle(cornerRadius:3))
            .overlay { RoundedRectangle(cornerRadius:3).strokeBorder(.secondary.opacity(0.25),lineWidth:0.6) }
            .fixedSize().accessibilityHidden(true)
    }
}

struct CommandFinder:View {
    let enabled:(SheetCommand)->Bool
    let choose:(SheetCommand)->Void
    let close:()->Void
    @State private var query=""
    @State private var index=0
    @FocusState private var searchFocus:Bool
    var matches:[SheetCommand] {
        let term=query.trimmingCharacters(in:.whitespacesAndNewlines)
        let filtered=SheetCommand.allCases.filter { term.isEmpty || $0.title.localizedStandardContains(term) || $0.key.caseInsensitiveCompare(term) == .orderedSame || ($0 == .preview && "Leertaste Space".localizedStandardContains(term)) }
        return filtered.filter(enabled)+filtered.filter { !enabled($0) }
    }
    func move(_ step:Int) { index=min(max(0,index+step),max(0,matches.filter(enabled).count-1)) }
    var body:some View {
        VStack(spacing:0) {
            HStack(spacing:10) {
                Image(systemName:"magnifyingglass").foregroundStyle(.secondary)
                TextField("Befehl oder Taste suchen",text:$query).textFieldStyle(.plain)
                    .focused($searchFocus).onSubmit { if matches.indices.contains(index),enabled(matches[index]) { choose(matches[index]) } }
                    .onKeyPress(.downArrow) { move(1);return .handled }
                    .onKeyPress(.upArrow) { move(-1);return .handled }
                Button(action:close) { Keycap(key:"esc") }.buttonStyle(.plain).keyboardShortcut(.cancelAction).accessibilityLabel("Schließen")
            }.padding(16)
            Divider()
            ScrollViewReader { reader in
                ScrollView {
                    LazyVStack(spacing:2) {
                        ForEach(Array(matches.enumerated()),id:\.element) { i,cmd in
                            Button { choose(cmd) } label:{
                                HStack { Text(cmd.title);Spacer();Keycap(key:cmd.key) }
                                    .padding(.horizontal,10).padding(.vertical,6).contentShape(Rectangle())
                                    .background(i==index && enabled(cmd) ? Color.accentColor.opacity(0.15) : .clear,in:RoundedRectangle(cornerRadius:5))
                            }.buttonStyle(.plain).disabled(!enabled(cmd)).id(cmd)
                        }
                        if matches.isEmpty { Text("Kein passender Befehl").foregroundStyle(.secondary).padding() }
                    }.padding(8)
                }.onChange(of:index) { _,i in if matches.indices.contains(i) { reader.scrollTo(matches[i]) } }
                .onChange(of:query) { _,_ in index=0; if let first=matches.first { reader.scrollTo(first,anchor:.top) } }
            }
            Divider()
            HStack { Keycap(key:"↑↓");Text("Navigieren");Keycap(key:"↵");Text("Ausführen");Spacer() }
                .font(.caption).foregroundStyle(.secondary).padding(10)
        }.frame(width:410,height:360).onAppear { searchFocus=true }
    }
}
