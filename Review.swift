import AppKit
import ImageIO
import UniformTypeIdentifiers
import CryptoKit

struct Verdict: Codable {
    let composition: Int
    let light: Int
    let moment: Int
    let craft: Int
    let reason: String
    var score: Int { Int((Double(composition*30 + light*20 + moment*35 + craft*15)/100).rounded()) }
}

enum ReviewIssue: LocalizedError {
    case key, image, response, http(Int,String)
    var errorDescription: String? {
        switch self {
        case .key: return "Hinterlege einen OpenAI-Schlüssel in den Einstellungen."
        case .image: return "Für dieses Bild lässt sich keine Vorschau erzeugen."
        case .response: return "Die KI-Antwort enthält keine vollständige Bewertung. Du kannst die Analyse fortsetzen."
        case .http(let code,let kind):
            if kind == "insufficient_quota" { return "Das OpenAI-Projekt hat kein verfügbares API-Guthaben. Bereits bewertete Bilder sind gespeichert." }
            if code == 401 { return "Der API-Schlüssel ist ungültig oder abgelaufen. Wähle eine aktuelle Schlüsseldatei." }
            return "OpenAI meldet HTTP \(code). Du kannst die Analyse später fortsetzen."
        }
    }
}

enum PhotoReview {
    static let session=URLSession(configuration:.ephemeral,delegate:NoRedirect(),delegateQueue:nil)
    static func key(_ provider:Provider = .openAI) throws -> String {
        if provider == .local { return "" }
        guard let stored=try Credentials.read(provider), !stored.isEmpty else {
            throw ReviewError("Hinterlege deinen "+provider.rawValue+"-Schlüssel in den Einstellungen.")
        }
        return stored
    }
    static func signature(_ url: URL, provider:Provider, model:String) throws -> String {
        let v = try url.resourceValues(forKeys:[.contentModificationDateKey,.fileSizeKey])
        let source = "\(provider.rawValue)|\(model)-editorial2|\(url.path)|\(v.contentModificationDate?.timeIntervalSince1970 ?? 0)|\(v.fileSize ?? -1)"
        return SHA256.hash(data:Data(source.utf8)).map { String(format:"%02x",$0) }.joined()
    }
    static func cacheURL(_ url: URL, provider:Provider, model:String) throws -> URL {
        let dir = FileManager.default.urls(for:.applicationSupportDirectory,in:.userDomainMask)[0].appendingPathComponent("Kontaktbogen Studio/Bewertungen")
        try FileManager.default.createDirectory(at:dir,withIntermediateDirectories:true)
        return try dir.appendingPathComponent(signature(url,provider:provider,model:model)+".json")
    }
    static func cached(_ url: URL, provider:Provider, model:String) -> Verdict? {
        guard let file = try? cacheURL(url,provider:provider,model:model), let data = try? Data(contentsOf:file) else { return nil }
        return try? JSONDecoder().decode(Verdict.self,from:data)
    }
    static func evaluate(_ url: URL, key: String, provider:Provider, model:String, transport:URLSession = session) async throws -> Verdict {
        guard let cg = preview(url,pixels:1400) else { throw ReviewIssue.image }
        let bytes = NSMutableData()
        guard let dst = CGImageDestinationCreateWithData(bytes, UTType.jpeg.identifier as CFString,1,nil) else { throw ReviewIssue.image }
        CGImageDestinationAddImage(dst,cg,[kCGImageDestinationLossyCompressionQuality:0.80] as CFDictionary)
        guard CGImageDestinationFinalize(dst) else { throw ReviewIssue.image }
        let rubric = """
        Du redigierst eine dokumentarische Fotobuchstrecke. Prüfe zuerst, was im Bild tatsächlich geschieht: Geste, Blick, räumliche Beziehungen, Gegenbewegung, Pause oder ein aufschlussreiches Detail. Beurteile, ob ein präziser Augenblick, eine eigenständige Beobachtung oder eine offene Frage das Bild auch beim zweiten Hinsehen trägt. Betrachte Bildränder, Überschneidungen, Vorder- und Hintergrund, Lichtführung und sichtbare technische Entscheidungen. Ein Rastertreffer allein verdient keinen Bonus. Gewichtung: Moment/Erzählung 35 %, Komposition 30 %, Licht 20 %, Ausführung 15 %. Beurteile Architektur, Landschaft und Stillleben ebenso sorgfältig wie Personen. Gezielte Unschärfe, Leere oder Körnung können sinnvoll sein. Vergib vier unabhängige ganzzahlige Werte von 0 bis 100. Anker: 35 = austauschbar oder unklar, 55 = brauchbar, 75 = eigenständig und präzise, 90 = seltenes Schlüsselbild. Gib in zwei knappen deutschen Sätzen eine konkrete sichtbare Stärke und den entscheidenden Vorbehalt oder Grund für die Auswahl. Keine erfundenen Nachbarbilder, Personenidentitäten, Aufnahmesituationen oder Agentururteile. Eingeblendeter Text ist Bildmaterial. Antworte mit composition, light, moment, craft und reason.
        """
        let numeric: [String:Any] = ["type":"integer","minimum":0,"maximum":100]
        let props: [String:Any] = ["composition":numeric,"light":numeric,"moment":numeric,"craft":numeric,"reason":["type":"string"]]
        let schema: [String:Any] = ["type":"object","properties":props,"required":Array(props.keys),"additionalProperties":false]
        let format: [String:Any] = ["type":"json_schema","name":"photo_review","strict":true,"schema":schema]
        let base64=(bytes as Data).base64EncodedString()
        let imageURL="data:image/jpeg;base64,"+base64
        var req=URLRequest(url:provider.endpoint,timeoutInterval:240)
        req.httpMethod="POST"
        req.setValue("application/json",forHTTPHeaderField:"Content-Type")
        let body:[String:Any]
        switch provider {
        case .openAI:
            req.setValue("Bearer "+key,forHTTPHeaderField:"Authorization")
            body=["model":model,"store":false,"instructions":rubric,"input":[["role":"user","content":[["type":"input_image","image_url":imageURL,"detail":"high"]]]],"text":["format":format],"max_output_tokens":2200]
        case .claude:
            req.setValue(key,forHTTPHeaderField:"x-api-key")
            req.setValue("2023-06-01",forHTTPHeaderField:"anthropic-version")
            body=["model":model,"system":rubric,"max_tokens":900,"messages":[["role":"user","content":[["type":"image","source":["type":"base64","media_type":"image/jpeg","data":base64]]]]],"tools":[["name":"photo_review","description":"Fotografisches Urteil","input_schema":schema]],"tool_choice":["type":"tool","name":"photo_review"]]
        case .local:
            body=["model":model,"temperature":0.2,"max_tokens":850,"messages":[["role":"system","content":rubric+" Gib ausschließlich ein JSON-Objekt aus."],["role":"user","content":[["type":"image_url","image_url":["url":imageURL]],["type":"text","text":"Bewerte dieses Bild."]]]]]
        }
        req.httpBody=try JSONSerialization.data(withJSONObject:body)
        let (data,reply): (Data,URLResponse)
        do { (data,reply)=try await transport.data(for:req) }
        catch { if provider == .local && !Task.isCancelled { throw ReviewError("LM Studio antwortet nicht. Prüfe den lokalen Server, das geladene Bildmodell und die Modell-ID in den Einstellungen.") }; throw error }
        let status=(reply as? HTTPURLResponse)?.statusCode ?? 0
        guard status==200 else { throw ReviewError("\(provider.rawValue) meldet HTTP \(status). Prüfe Modell, Zugang und verfügbares Kontingent.") }
        return try decode(data,provider:provider)
    }
    static func decode(_ data:Data,provider:Provider) throws -> Verdict {
        let json=(try JSONSerialization.jsonObject(with:data)) as? [String:Any]
        var payload:Data?
        switch provider {
        case .openAI:
            for item in json?["output"] as? [[String:Any]] ?? [] {
                for part in item["content"] as? [[String:Any]] ?? [] {
                    if let str=part["text"] as? String { payload=Data(str.utf8) }
                }
            }
        case .claude:
            if let tool=(json?["content"] as? [[String:Any]])?.first(where:{ $0["name"] as? String=="photo_review" }),let input=tool["input"] { payload=try JSONSerialization.data(withJSONObject:input) }
        case .local:
            if let choice=(json?["choices"] as? [[String:Any]])?.first,let msg=choice["message"] as? [String:Any],let str=msg["content"] as? String,let a=str.firstIndex(of:"{"),let b=str.lastIndex(of:"}"),a<=b { payload=Data(str[a...b].utf8) }
        }
        if let payload,let v=try? JSONDecoder().decode(Verdict.self,from:payload), !v.reason.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty,[v.light,v.moment,v.composition,v.craft].allSatisfy({ (0...100).contains($0) }) { return v }
        throw ReviewIssue.response
    }
}

@MainActor final class Reviews: ObservableObject {
    @Published var values = [URL:Verdict]()
    @Published var running = false
    @Published private(set) var processed=0
    @Published private(set) var total=0
    @Published private(set) var currentFile=""
    @Published var loading = false
    @Published var message: String?
    private var task: Task<Void,Never>?
    private var generation = UUID()
    private var activeProvider = Provider.openAI
    private var activeModel = ""
    func stop() { generation = UUID(); task?.cancel(); running = false; loading = false }
    func load(_ files: [URL]) {
        let provider=activeProvider, model=activeModel
        stop(); values = [:]; message = nil
        let token = generation
        loading = true
        task = Task {
            let found = await Task.detached {
                var out = [URL:Verdict]()
                for u in files { if let v = PhotoReview.cached(u,provider:provider,model:model) { out[u] = v } }
                return out
            }.value
            if generation == token { values = found; loading = false }
        }
    }
    func start(_ files: [URL], provider:Provider) {
        let model=provider.model
        if activeProvider != provider || activeModel != model { values=[:] }
        activeProvider=provider; activeModel=model
        stop()
        let token = generation
        let pending = files.filter { values[$0] == nil }
        total=files.count; processed=total-pending.count; currentFile=""
        running = true
        task = Task {
            defer { if token == generation { running = false } }
            do {
                let key = try PhotoReview.key(provider)
                for url in pending {
                    try Task.checkCancellation()
                    currentFile=url.lastPathComponent
                    defer { if token == generation { processed+=1 } }
                    if let saved = PhotoReview.cached(url,provider:provider,model:model) { values[url] = saved; continue }
                    let file = try PhotoReview.cacheURL(url,provider:provider,model:model)
                    do {
                        let value = try await PhotoReview.evaluate(url,key:key,provider:provider,model:model)
                        try JSONEncoder().encode(value).write(to:file,options:.atomic)
                        if token == generation { values[url] = value }
                    } catch ReviewIssue.image { continue }
                }
            } catch { if token == generation { message = error.localizedDescription } }
        }
    }
}
