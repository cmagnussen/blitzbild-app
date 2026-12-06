import AppKit
import Combine
import UniformTypeIdentifiers
import CryptoKit

struct Entry: Codable {
    let modified: Date?
    let size: Int?
    let value: Metrics
}

func catalog(_ folder: URL) throws -> [URL] {
    try FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: [.isRegularFileKey, .contentTypeKey], options: [.skipsHiddenFiles]).filter {
        let v = try? $0.resourceValues(forKeys: [.isRegularFileKey, .contentTypeKey])
        return v?.isRegularFile == true && v?.contentType?.conforms(to: .image) == true
    }.sorted { $0.lastPathComponent.localizedStandardCompare($1.lastPathComponent) == .orderedAscending }
}

func ranks(_ values: [String: Entry]) -> [String: Int] {
    func percentiles(_ numbers: [Double]) -> [Double: Double] {
        let sorted = numbers.sorted()
        var result = [Double: Double]()
        for (i, n) in sorted.enumerated() where result[n] == nil {
            result[n] = sorted.count == 1 ? 0.5 : Double(i) / Double(sorted.count - 1)
        }
        return result
    }
    let g = percentiles(values.values.map { $0.value.golden })
    let d = percentiles(values.values.map { $0.value.diagonal })
    let aesthetics=percentiles(values.values.compactMap { $0.value.aesthetic })
    return values.mapValues { entry in
        let geometry=(g[entry.value.golden]! + d[entry.value.diagonal]!)/2
        let overall=entry.value.aesthetic.flatMap { aesthetics[$0] }.map { geometry*0.55 + $0*0.45 } ?? geometry
        return Int((overall*100).rounded())
    }
}

func copySelection(_ items: [URL], to target: URL, best: URL? = nil) throws {
    let fm = FileManager.default
    let stage = target.deletingLastPathComponent().appendingPathComponent(".kontaktbogen-" + UUID().uuidString)
    try fm.createDirectory(at: stage, withIntermediateDirectories: false)
    defer { try? fm.removeItem(at: stage) }
    var manifest = best == nil ? "Position\tDateiname\n" : "Position\tDateiname\tBest Shot\n"
    for (i, u) in items.enumerated() {
        let name = String(format: "%04d – ", i + 1) + u.lastPathComponent
        try fm.copyItem(at: u, to: stage.appendingPathComponent(name))
        manifest += "\(i+1)\t\(u.lastPathComponent.replacingOccurrences(of: "\t", with: " ").replacingOccurrences(of: "\n", with: " "))"
        if best != nil { manifest += u == best ? "\tBest Shot" : "\t" }
        manifest += "\n"
    }
    try manifest.write(to: stage.appendingPathComponent("Auswahl.tsv"), atomically: true, encoding: .utf8)
    try fm.moveItem(at: stage, to: target)
}

@MainActor final class Library: ObservableObject {
    @Published var rejected = [String]() { didSet { refreshVisibleCount() } }
    @Published var exportFolder: URL?
    private(set) var visibleCount=0
    private func refreshVisibleCount() { visibleCount=visibleFiles.count }
    var visibleFiles: [URL] {
        let hidden=Set(rejected)
        return files.filter { !hidden.contains($0.lastPathComponent) }
    }
    func reject(_ url: URL) {
        guard files.contains(url), !rejected.contains(url.lastPathComponent) else { return }
        let undoKey=selectionKey+".undo."+url.lastPathComponent
        UserDefaults.standard.set(picks.firstIndex(of:url),forKey:undoKey)
        UserDefaults.standard.set(best==url,forKey:undoKey+".best")
        rejected.append(url.lastPathComponent)
        UserDefaults.standard.set(rejected,forKey:selectionKey+".rejected")
        if picks.contains(url) { toggle(url) }
    }
    func restoreLast() -> URL? {
        guard let name=rejected.popLast() else { return nil }
        UserDefaults.standard.set(rejected,forKey:selectionKey+".rejected")
        guard let u=files.first(where:{ $0.lastPathComponent==name }) else { return nil }
        let undoKey=selectionKey+".undo."+name
        if let position=UserDefaults.standard.object(forKey:undoKey) as? Int, !picks.contains(u) {
            picks.insert(u,at:min(position,picks.count))
            if best==nil && UserDefaults.standard.bool(forKey:undoKey+".best") { best=u }
            save()
        }
        UserDefaults.standard.removeObject(forKey:undoKey)
        UserDefaults.standard.removeObject(forKey:undoKey+".best")
        return u
    }
    func rememberExport(_ destination:URL, from source:URL,bookID:String) {
        let key=Self.folderKey(source)+(bookID=="original" ? "" : "."+bookID)+".export"
        UserDefaults.standard.set(destination.path,forKey:key)
        if folder==source && self.bookID==bookID { exportFolder=destination }
    }
    static func folderKey(_ url:URL) -> String {
        "Auswahl."+SHA256.hash(data:Data(url.standardizedFileURL.path.utf8)).map { String(format:"%02x",$0) }.joined()
    }
    struct Book: Codable, Identifiable {
        let id:String
        var name:String
        var goal:String
    }
    @Published var books=[Book]()
    @Published var bookID=""
    var book:Book? { books.first { $0.id == bookID } }
    func saveBook(id:String, name:String, goal:String) {
        guard let folder else { return }
        let entry=Book(id:id,name:name,goal:goal)
        if let i=books.firstIndex(where:{ $0.id == id }) { books[i]=entry } else { books.append(entry) }
        let base=Self.folderKey(folder)
        UserDefaults.standard.set(try? JSONEncoder().encode(books),forKey:base+".books")
        UserDefaults.standard.set(id,forKey:base+".bookID")
        if id != bookID { open(folder) }
    }
    @Published var best: URL?
    @Published var protectedNames = Set<String>()
    @Published var useVision = false
    func bestShot(_ url: URL) {
        guard files.contains(url) else { return }
        best = best == url ? nil : url
        if best != nil && !picks.contains(url) { picks.append(url) }
        save()
    }
    func protect(_ url: URL) {
        let name = url.lastPathComponent
        if protectedNames.contains(name) { protectedNames.remove(name) } else { protectedNames.insert(name) }
        UserDefaults.standard.set(Array(protectedNames),forKey:Self.folderKey(url.deletingLastPathComponent())+".private")
        if useVision, let folder { open(folder, vision:true) }
    }
    func allowed(_ urls: [URL]) -> [URL] { let current=Set(visibleFiles); return urls.filter { current.contains($0) && !protectedNames.contains($0.lastPathComponent) } }
    @Published var folder: URL?
    @Published var files = [URL]() { didSet { refreshVisibleCount() } }
    private(set) var pickPositions=[URL:Int]()
    @Published var picks = [URL]() {
        didSet { pickPositions.removeAll(keepingCapacity:true); for (i,u) in picks.enumerated() { pickPositions[u]=i } }
    }
    @Published var scores = [String: Int]()
    @Published var status = "Öffne einen Bildordner."
    @Published var error: String?
    @Published var visionProcessed=0
    @Published var visionTotal=0
    @Published var busy = false
    private var worker: Task<Void, Never>?
    private var selectionKey = ""

    func save() { UserDefaults.standard.set(best?.lastPathComponent,forKey:selectionKey+".best"); UserDefaults.standard.set(picks.map(\.lastPathComponent), forKey: selectionKey) }
    func toggle(_ url: URL) {
        if picks.contains(url) { picks.removeAll { $0 == url }; if best == url { best=nil } } else { picks.append(url) }
        save()
    }
    func open(_ url: URL, vision: Bool? = nil) {
        worker?.cancel()
        let key = SHA256.hash(data: Data(url.standardizedFileURL.path.utf8)).map { String(format:"%02x", $0) }.joined()
        folder = url
        scores = [:]
        picks = []
        files = []
        visionProcessed=0; visionTotal=0; busy = true
        status = "Lese Bildordner …"
        let base = Self.folderKey(url)
        books=UserDefaults.standard.data(forKey:base+".books").flatMap { try? JSONDecoder().decode([Book].self,from:$0) } ?? [Book(id:"original",name:url.lastPathComponent,goal:"")]
        bookID=UserDefaults.standard.string(forKey:base+".bookID") ?? "original"
        selectionKey=bookID == "original" ? base : base+"."+bookID
        rejected=UserDefaults.standard.stringArray(forKey:selectionKey+".rejected") ?? []
        exportFolder=UserDefaults.standard.string(forKey:selectionKey+".export").flatMap { FileManager.default.fileExists(atPath:$0) ? URL(fileURLWithPath:$0,isDirectory:true) : nil }
        best=nil
        if let vision { UserDefaults.standard.set(vision,forKey:selectionKey+".vision") }
        useVision=UserDefaults.standard.bool(forKey:selectionKey+".vision")
        protectedNames=Set(UserDefaults.standard.stringArray(forKey:base+".private") ?? [])
        let exclusions=protectedNames.union(rejected)
        let analyze=useVision
        let favorite=UserDefaults.standard.string(forKey:selectionKey+".best")
        let saved = UserDefaults.standard.stringArray(forKey: selectionKey) ?? []
        worker = Task.detached(priority: .userInitiated) { [weak self] in
            do {
                let urls = try catalog(url)
                let names = Dictionary(uniqueKeysWithValues: urls.map { ($0.lastPathComponent, $0) })
                await MainActor.run { if self?.folder == url && !Task.isCancelled {
                    self?.visionTotal=urls.count; self?.files = urls
                    self?.picks = saved.compactMap { names[$0] }
                    self?.best = favorite.flatMap { names[$0] }
                    if !analyze { self?.busy=false; self?.status="Manuelle Sichtung" }
                }}
                guard analyze else { return }
                let cache = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0].appendingPathComponent("de.kontaktbogen.native")
                let file = cache.appendingPathComponent(key + "-vision2.json")
                let old = (try? JSONDecoder().decode([String:Entry].self, from: Data(contentsOf: file))) ?? [:]
                var entries = [String:Entry]()
                for (i,u) in urls.enumerated() {
                    if Task.isCancelled { return }
                    let v = try? u.resourceValues(forKeys: [.contentModificationDateKey,.fileSizeKey])
                    let name = u.lastPathComponent
                    if exclusions.contains(name) { continue }
                    if let cached = old[name], v != nil, cached.modified == v?.contentModificationDate, cached.size == v?.fileSize { entries[name] = cached }
                    else if let value = autoreleasepool(invoking: { preview(u,pixels: 768).flatMap { try? measure($0) } }) {
                        entries[name] = Entry(modified: v?.contentModificationDate, size: v?.fileSize, value: value)
                    }
                    if urls.count<=32 || i % 8 == 0 { await MainActor.run { if self?.folder == url && !Task.isCancelled { self?.visionProcessed=i+1; self?.status = "Bewerte lokal · \(i+1) von \(urls.count)" } } }
                }
                if Task.isCancelled { return }
                try? FileManager.default.createDirectory(at: cache, withIntermediateDirectories: true)
                try? JSONEncoder().encode(entries).write(to: file, options: .atomic)
                let finished = ranks(entries)
                await MainActor.run { if self?.folder == url && !Task.isCancelled {
                    self?.visionProcessed=urls.count; self?.scores = finished
                    self?.busy = false
                    self?.status = urls.isEmpty ? "Dieser Ordner enthält keine Bilddateien." : "\(finished.count) von \(urls.count) Bildern lokal bewertet"
                }}
            } catch {
                await MainActor.run { if self?.folder == url && !Task.isCancelled { self?.busy = false; self?.status = "Ordner konnte nicht gelesen werden."; self?.error = error.localizedDescription } }
            }
        }
    }
}
