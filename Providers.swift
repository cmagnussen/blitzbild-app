import SwiftUI
import Security

enum Provider: String, CaseIterable, Identifiable {
    var id:String { rawValue }
    case openAI = "OpenAI", claude = "Claude", local = "LM Studio"
    var icon: String { switch self { case .openAI: return "sparkles"; case .claude: return "sun.max"; case .local: return "desktopcomputer" } }
    var defaultModel: String { switch self { case .openAI: return "gpt-5.4"; case .claude: return "claude-sonnet-4-6"; case .local: return "qwen/qwen3-vl-4b" } }
    var model: String {
        let custom = UserDefaults.standard.string(forKey:"model."+rawValue)?.trimmingCharacters(in:.whitespacesAndNewlines) ?? ""
        return custom.isEmpty ? defaultModel : custom
    }
    var stableModels:[String] {
        switch self {
        case .openAI: return ["gpt-6.1-terra","gpt-6.2-astra","gpt-6.2-sol","gpt-5.4","gpt-5.4-mini"]
        case .claude: return ["claude-opus-5-5","claude-sonnet-5-5","claude-sonnet-4-6"]
        case .local: return []
        }
    }
    func availableModels(key:String) async throws -> [String] {
        let url=self == .openAI ? "https://api.openai.com/v1/models" : "https://api.anthropic.com/v1/models?limit=1000"
        var req=URLRequest(url:URL(string:url)!,timeoutInterval:15)
        if self == .openAI { req.setValue("Bearer "+key,forHTTPHeaderField:"Authorization") }
        else { req.setValue(key,forHTTPHeaderField:"x-api-key"); req.setValue("2023-06-01",forHTTPHeaderField:"anthropic-version") }
        let (data,response)=try await PhotoReview.session.data(for:req)
        guard (response as? HTTPURLResponse)?.statusCode==200,
            let json=try JSONSerialization.jsonObject(with:data) as? [String:Any],let list=json["data"] as? [[String:Any]]
        else { throw ReviewError("Modellliste konnte nicht geprüft werden.") }
        let ids=Set(list.compactMap { $0["id"] as? String })
        return stableModels.filter(ids.contains)
    }
    var endpoint: URL {
        switch self {
        case .openAI: return URL(string:"https://api.openai.com/v1/responses")!
        case .claude: return URL(string:"https://api.anthropic.com/v1/messages")!
        case .local: return URL(string:"http://127.0.0.1:1234/v1/chat/completions")!
        }
    }
}

struct ReviewError: LocalizedError {
    let message: String
    init(_ message: String) { self.message=message }
    var errorDescription: String? { message }
}

enum Credentials {
    static func query(_ p: Provider) -> [String:Any] {
        [kSecClass as String:kSecClassGenericPassword,kSecAttrService as String:"de.kontaktbogen.studio.api",kSecAttrAccount as String:p.rawValue]
    }
    static func read(_ p: Provider) throws -> String? {
        var q=query(p); q[kSecReturnData as String]=true
        var item:CFTypeRef?
        let status=SecItemCopyMatching(q as CFDictionary,&item)
        if status==errSecItemNotFound { return nil }
        guard status==errSecSuccess, let d=item as? Data, let key=String(data:d,encoding:.utf8) else { throw ReviewError("Der Schlüsselbund konnte nicht gelesen werden (\(status)).") }
        return key
    }
    static func write(_ value:String, _ p:Provider) throws {
        let data=Data(value.utf8)
        var q=query(p)
        var status=SecItemUpdate(q as CFDictionary,[kSecValueData as String:data] as CFDictionary)
        if status==errSecItemNotFound {
            q[kSecValueData as String]=data
            q[kSecAttrAccessible as String]=kSecAttrAccessibleWhenUnlockedThisDeviceOnly
            status=SecItemAdd(q as CFDictionary,nil)
        }
        guard status==errSecSuccess else { throw ReviewError("Speichern im Schlüsselbund fehlgeschlagen (\(status)).") }
    }
}

struct ProviderSettings: View {
    @State private var provider=Provider.openAI
    @State private var model=""
    @State private var secret=""
    @State private var localModels:[String]=[]
    @State private var status=""
    @State private var verified:[String]?
    @State private var revision=0
    func refresh() {
        secret=""; model=provider.model
        if provider == .local { status="Lokaler Server · 127.0.0.1:1234"; return }
        do { _ = try PhotoReview.key(provider); status="API-Schlüssel eingerichtet" }
        catch { status=error.localizedDescription }
    }
    var body: some View {
        Form {
            Picker("Anbieter",selection:$provider) { ForEach(Provider.allCases,id:\.self) { Text($0.rawValue) } }.pickerStyle(.segmented)
            if provider == .local {
                Button("Modelle auf diesem Mac abrufen") {
                    Task {
                        do {
                            let (data,response)=try await PhotoReview.session.data(from:URL(string:"http://127.0.0.1:1234/v1/models")!)
                            guard (response as? HTTPURLResponse)?.statusCode==200,
                                  let json=try JSONSerialization.jsonObject(with:data) as? [String:Any],
                                  let records=json["data"] as? [[String:Any]] else { throw ReviewError("Modellliste nicht verfügbar.") }
                            localModels=records.compactMap { $0["id"] as? String }
                            if provider == .local { status=localModels.isEmpty ? "Kein Modell geladen." : "Wähle ein Modell mit Bildeingabe." }
                        } catch { if provider == .local { status="Lokalen Server in LM Studio starten." } }
                    }
                }
                if !localModels.isEmpty {
                    Menu("Geladene Modelle") { ForEach(localModels,id:\.self) { id in Button(id) { model=id } } }
                }
            }
            if provider == .local { TextField("Modell-ID",text:$model,prompt:Text(provider.defaultModel)) }
            else {
                let choices=verified ?? provider.stableModels
                if choices.isEmpty { Text("Keine der unterstützten stabilen Modellversionen verfügbar.") }
                else { Picker("Bildmodell",selection:$model) { ForEach(choices,id:\.self) { Text($0).tag($0) } } }
            }
            if provider != .local {
                SecureField("API-Schlüssel",text:$secret,prompt:Text("Neuen Schlüssel hinterlegen"))
                Text("Neue Schlüssel werden im macOS-Schlüsselbund gespeichert.").font(.caption).foregroundStyle(.secondary)
            } else {
                Text("Lade ein Bildmodell in LM Studio und starte dort den lokalen Server auf Port 1234. Trage die dort angezeigte Modell-ID ein.").fixedSize(horizontal:false,vertical:true)
                HStack { Link("Qwen3-VL 4B",destination:URL(string:"https://lmstudio.ai/models/qwen/qwen3-vl-4b")!); Link("Gemma 3 4B",destination:URL(string:"https://lmstudio.ai/models/google/gemma-3-4b")!) }
            }
            HStack { Text(status).font(.caption).foregroundStyle(.secondary); Spacer()
                Button("Speichern") {
                    do {
                        let value=secret.trimmingCharacters(in:.whitespacesAndNewlines)
                        if !value.isEmpty && provider != .local { try Credentials.write(value,provider) }
                        UserDefaults.standard.set(model.trimmingCharacters(in:.whitespacesAndNewlines),forKey:"model."+provider.rawValue)
                        revision += 1; refresh(); status="Gespeichert · "+status
                    } catch { status=error.localizedDescription }
                }
            }
        }.formStyle(.grouped).padding(10).frame(width:510).task(id:provider.rawValue+String(revision)) {
            verified=nil; refresh()
            let chosen=provider
            guard chosen != .local, let key=try? PhotoReview.key(chosen) else { return }
            do {
                let models=try await chosen.availableModels(key:key)
                guard !Task.isCancelled && provider==chosen else { return }
                verified=models
                if !models.contains(model),let first=models.first { model=first }
                status="API geprüft · "+String(models.count)+" stabile Bildmodelle"
            } catch { if !Task.isCancelled { status="Modellliste nicht verifiziert · empfohlene Modelle angezeigt" } }
        }
    }
}

final class NoRedirect: NSObject, URLSessionTaskDelegate {
    func urlSession(_ session:URLSession,task:URLSessionTask,willPerformHTTPRedirection response:HTTPURLResponse,newRequest request:URLRequest,completionHandler:@escaping(URLRequest?)->Void) { completionHandler(nil) }
}
