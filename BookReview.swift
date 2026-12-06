import SwiftUI
import CoreText
import ImageIO
import UniformTypeIdentifiers

struct BookEditor:View {
    @ObservedObject var library:Library
    @Environment(\.dismiss) private var dismiss
    @State private var id=""
    @State private var name=""
    @State private var goal=""
    private func load(_ book:Library.Book?) {
        id=book?.id ?? UUID().uuidString
        name=book?.name ?? ""
        goal=book?.goal ?? ""
    }
    var body:some View {
        VStack(alignment:.leading,spacing:15) {
            HStack { Text("Buchziel").font(.title.bold()); Spacer()
                Menu("Bücher") {
                    ForEach(library.books) { book in Button(book.name){load(book)} }
                    Divider(); Button("Neues Buch"){load(nil)}
                }.fixedSize()
            }
            TextField("Buchtitel",text:$name).textFieldStyle(.roundedBorder)
            Text("Was soll dieses Buch erzählen?").font(.headline)
            TextEditor(text:$goal).font(.body).frame(height:78).padding(5)
                .overlay(RoundedRectangle(cornerRadius:5).stroke(.secondary.opacity(0.35)))
            HStack { Spacer();Button("Abbrechen"){dismiss()}.keyboardShortcut(.cancelAction)
                Button("Buch speichern"){
                    library.saveBook(id:id,name:name.trimmingCharacters(in:.whitespacesAndNewlines),goal:goal.trimmingCharacters(in:.whitespacesAndNewlines));dismiss()
                }.keyboardShortcut(.defaultAction).disabled(name.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty || goal.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty)
            }
        }.padding(22).frame(idealWidth:460).onAppear { load(library.book) }
    }
}

struct BookVerdict:Decodable {
    let ranking:[Int]
    let reason:String
}
enum BookComparison {
    static func sheet(_ urls:[URL]) throws -> Data {
        guard urls.count>=2 else { throw ReviewError("Markiere mindestens zwei Varianten.") }
        let columns=Int(ceil(sqrt(Double(urls.count))))
        let cell=min(540,2300/columns), rows=(urls.count+columns-1)/columns
        guard cell>=140 else { throw ReviewError("Für diesen Vergleich sind die Vorschauen zu klein. Vergleiche eine kleinere Gruppe.") }
        guard let ctx=CGContext(data:nil,width:columns*cell,height:rows*cell,bitsPerComponent:8,bytesPerRow:0,space:CGColorSpace(name:CGColorSpace.sRGB)!,bitmapInfo:CGImageAlphaInfo.noneSkipLast.rawValue) else { throw ReviewIssue.image }
        ctx.setFillColor(gray:0.11,alpha:1);ctx.fill(CGRect(x:0,y:0,width:columns*cell,height:rows*cell))
        for (i,url) in urls.enumerated() {
            try Task.checkCancellation()
            guard let cg=preview(url,pixels:cell) else { throw ReviewIssue.image }
            let x=CGFloat((i%columns)*cell),y=CGFloat((rows-1-i/columns)*cell)
            let space=CGFloat(cell-36),scale=space/CGFloat(max(cg.width,cg.height))
            let w=CGFloat(cg.width)*scale,h=CGFloat(cg.height)*scale
            ctx.draw(cg,in:CGRect(x:x+(CGFloat(cell)-w)/2,y:y+30+(space-h)/2,width:w,height:h))
            let label=NSAttributedString(string:String(i+1),attributes:[.font:NSFont.monospacedDigitSystemFont(ofSize:19,weight:.bold),.foregroundColor:NSColor.white])
            ctx.textPosition=CGPoint(x:x+CGFloat(cell)/2-6,y:y+6);CTLineDraw(CTLineCreateWithAttributedString(label),ctx)
        }
        let bytes=NSMutableData()
        guard let cg=ctx.makeImage(),let dest=CGImageDestinationCreateWithData(bytes,UTType.jpeg.identifier as CFString,1,nil) else { throw ReviewIssue.image }
        CGImageDestinationAddImage(dest,cg,[kCGImageDestinationLossyCompressionQuality:0.88] as CFDictionary)
        guard CGImageDestinationFinalize(dest) else { throw ReviewIssue.image }
        return bytes as Data
    }
    static func compare(_ urls:[URL],goal:String,provider:Provider) async throws -> BookVerdict {
        let prompt="Vergleiche die nummerierten Varianten als Fotobuchredaktion anhand des folgenden Buchziels. Wähle genau einen Favoriten. Begründe in zwei deutschen Sätzen mit sichtbaren Details, warum er Platz zwei schlägt. Gib ausschließlich JSON mit ranking (alle Bildnummern absteigend, jede genau einmal) und reason (Text) aus. Buchziel: "+goal
        let image="data:image/jpeg;base64,"+(try sheet(urls)).base64EncodedString()
        var req=URLRequest(url:provider.endpoint,timeoutInterval:240)
        req.httpMethod="POST";req.setValue("application/json",forHTTPHeaderField:"Content-Type")
        let body:[String:Any]
        if provider == .local {
            body=["model":provider.model,"temperature":0.2,"max_tokens":700,"messages":[["role":"system","content":prompt],["role":"user","content":[["type":"image_url","image_url":["url":image]],["type":"text","text":"Vergleiche diese Varianten."]]]]]
        } else {
            req.setValue("Bearer "+(try PhotoReview.key(provider)),forHTTPHeaderField:"Authorization")
            let schema:[String:Any]=["type":"object","properties":["ranking":["type":"array","items":["type":"integer"]],"reason":["type":"string"]],"required":["ranking","reason"],"additionalProperties":false]
            body=["model":provider.model,"store":false,"instructions":prompt,"input":[["role":"user","content":[["type":"input_image","image_url":image,"detail":"high"]]]],"text":["format":["type":"json_schema","name":"book_comparison","strict":true,"schema":schema]],"max_output_tokens":2200]
        }
        req.httpBody=try JSONSerialization.data(withJSONObject:body)
        let (data,response)=try await PhotoReview.session.data(for:req)
        guard let http=response as? HTTPURLResponse,http.statusCode==200 else { throw ReviewError("Vergleich fehlgeschlagen (HTTP "+String((response as? HTTPURLResponse)?.statusCode ?? 0)+"). Prüfe Modell und Verbindung.") }
        let json=try JSONSerialization.jsonObject(with:data) as? [String:Any]
        let reply:String?
        if provider == .local {
            let item=(json?["choices"] as? [[String:Any]])?.first
            reply=(item?["message"] as? [String:Any])?["content"] as? String
        } else {
            reply=(json?["output"] as? [[String:Any]])?.flatMap { $0["content"] as? [[String:Any]] ?? [] }.compactMap { $0["text"] as? String }.first
        }
        guard let reply,let a=reply.firstIndex(of:"{"),let b=reply.lastIndex(of:"}"),a<=b,
              let v=try? JSONDecoder().decode(BookVerdict.self,from:Data(reply[a...b].utf8)), v.ranking.count==urls.count,Set(v.ranking)==Set(1...urls.count),!v.reason.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty else { throw ReviewError("Das Modell hat keine vollständige Rangfolge geliefert. Bitte erneut vergleichen.") }
        return v
    }
}

struct VariantPanel:View {
    @ObservedObject var library:Library
    let photos:[URL]
    let accept:(URL)->Void
    @Environment(\.dismiss) private var dismiss
    @State private var provider=Provider.local
    @State private var goal=""
    @State private var verdict:BookVerdict?
    @State private var error:String?
    @State private var task:Task<Void,Never>?
    private var sequence:[URL] { verdict?.ranking.map { photos[$0-1] } ?? photos }
    private func start() {
        let value=goal.trimmingCharacters(in:.whitespacesAndNewlines)
        guard let book=library.book,!value.isEmpty,library.allowed(photos)==photos else { return }
        if book.goal != value { library.saveBook(id:book.id,name:book.name,goal:value) }
        error=nil; verdict=nil
        task=Task {
            defer {task=nil}
            do { let answer=try await BookComparison.compare(photos,goal:value,provider:provider); try Task.checkCancellation();verdict=answer }
            catch { if !Task.isCancelled { self.error=error.localizedDescription } }
        }
    }
    var body:some View {
        VStack(alignment:.leading,spacing:12) {
            HStack { Text("Variantenvergleich").font(.title2.bold()); Spacer();Text(library.book?.name ?? "").foregroundStyle(.secondary).lineLimit(1) }
            TextField("Buchziel festlegen",text:$goal,axis:.vertical).lineLimit(1...3).textFieldStyle(.roundedBorder).disabled(task != nil).onChange(of:goal){_,_ in verdict=nil}
            ScrollView {
                LazyVGrid(columns:[GridItem(.adaptive(minimum:65,maximum:112),spacing:5)],alignment:.leading,spacing:7) {
                    ForEach(Array(sequence.enumerated()),id:\.element) { index,u in
                        VStack(alignment:.leading,spacing:3) {
                            Photograph(url:u,pixels:420,guide:.off,turns:0).aspectRatio(1.25,contentMode:.fit)
                                .overlay { if verdict != nil && index==0 { Rectangle().strokeBorder(.yellow,lineWidth:3) } }
                            HStack(spacing:3) {
                                Text(String(format:"%02d",(photos.firstIndex(of:u) ?? index)+1)).foregroundStyle(.secondary)
                                Text(u.deletingPathExtension().lastPathComponent).lineLimit(1).truncationMode(.head)
                            }.font(.caption2.monospacedDigit())
                        }
                    }
                }
            }.frame(height:photos.count<=5 ? 102 : 175)
            if let verdict,let first=sequence.first {
                Text("Favorit · "+first.deletingPathExtension().lastPathComponent).font(.headline)
                Text(verdict.reason).font(.body).textSelection(.enabled)
            }
            Picker("Modell",selection:$provider) { Text("Lokal · LM Studio").tag(Provider.local);Text("Cloud · OpenAI").tag(Provider.openAI) }.labelsHidden().pickerStyle(.segmented).disabled(task != nil).onChange(of:provider){_,_ in verdict=nil;error=nil}
            Text(provider.model+" · "+(provider == .local ? "Auswertung auf diesem Mac" : "Buchziel und markierte Vorschauen werden an OpenAI gesendet")).font(.caption).foregroundStyle(.secondary)
            if task != nil {
                VStack(alignment:.leading,spacing:5) {
                    Text("Vergleicht \(photos.count) Varianten fürs Buch …").font(.caption.weight(.medium))
                    ProgressView().progressViewStyle(.linear).tint(.yellow).accessibilityLabel("Variantenvergleich läuft")
                }
            }
            if let error { Text(error).font(.caption).foregroundStyle(.red) }
            HStack {
                Button("Schließen"){task?.cancel();dismiss()}.keyboardShortcut(.cancelAction)
                Spacer()
                if task != nil { EmptyView() }
                else if let first=sequence.first, verdict != nil { Button("Favorit übernehmen"){accept(first)}.keyboardShortcut(.defaultAction) }
                else { Button("Vergleich starten",action:start).keyboardShortcut(.defaultAction).disabled(goal.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty || photos.count<2) }
            }
        }.padding(20).frame(minWidth:380,idealWidth:540,maxWidth:560).onAppear { goal=library.book?.goal ?? "" }.onDisappear { task?.cancel() }
    }
}
