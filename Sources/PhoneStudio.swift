import SwiftUI
import SceneKit

struct Phone: Codable, Equatable, Identifiable {
    var id = UUID()
    var brand = "Kikwox"
    var model = "One"
    var os = "Kikwox OS"
    var body = 0
    var accent = 0
    var wallpaper = 0
    var round = true
    var display = 6.1
    var ram = 8
    var storage = 128
    var battery = 4000
    var cameras = 2
    var chip = "K1"
    var price = 599
    var note = ""
    var refresh: Int? = nil
    var material: String? = nil
    var thickness: Double? = nil
    var segment: String? = nil
    var slogan: String? = nil
    var glass: Bool? = nil
    var cameraMP: Int? = nil
    var alwaysOn: Bool? = nil
    var haptics: Bool? = nil
    var panelType: String? = nil
    var resolution: String? = nil
    var peakNits: Int? = nil
    var cutout: String? = nil
    var charging: Int? = nil
    var wireless: Bool? = nil
    var network: String? = nil
    var water: String? = nil
    var zoom: Int? = nil
    var nightMode: Bool? = nil
    var video: String? = nil
    var widgets: Bool? = nil
    var dock: Bool? = nil
    var motion: Bool? = nil
    var batch: Int? = nil
    var osStyle: String? = nil
    var osVersion: String? = nil
    var columns: Int? = nil
    var iconStyle: String? = nil
    var showLabels: Bool? = nil
    var batteryPercent: Bool? = nil
    var clockStyle: String? = nil
    var navigationStyle: String? = nil
    var appNames: [String:String]? = nil
    var appSymbols: [String:String]? = nil
    var hiddenApps: [String]? = nil
    var dockApps: [String]? = nil
    var lockMessage: String? = nil
    var lockNotifications: Bool? = nil
    var controlTiles: [String]? = nil
    var installedApps: [String]? = nil
    var systemOptions: [String:Bool]? = nil
    var systemValues: [String:String]? = nil
}
struct Save: Codable {
    var phone = Phone()
    var released: [Phone] = []
    var cash = 100000
    var sold = 0
}
let palette: [Color] = [.cyan,.purple,.green,.orange,.pink,.blue]
let finishes: [UIColor] = [.darkGray,.systemGray,.systemBlue,.systemPurple,.systemGreen]
let wallpapers: [[Color]] = [
    [Color(red:0.05,green:0.12,blue:0.23),Color(red:0.27,green:0.48,blue:0.65)],
    [Color(red:0.04,green:0.20,blue:0.22),Color(red:0.24,green:0.49,blue:0.45)],
    [Color(red:0.15,green:0.12,blue:0.22),Color(red:0.48,green:0.39,blue:0.53)],
    [Color(red:0.18,green:0.12,blue:0.09),Color(red:0.55,green:0.42,blue:0.30)],
    [Color(red:0.07,green:0.08,blue:0.10),Color(red:0.35,green:0.39,blue:0.43)],
    [Color(red:0.11,green:0.16,blue:0.26),Color(red:0.41,green:0.50,blue:0.69)]
]
@main struct StudioApp: App {
    var body: some Scene { WindowGroup { Studio().preferredColorScheme(.dark) } }
}
struct Studio: View {
    @State private var save: Save = {
        guard let data = UserDefaults.standard.data(forKey: "studio"), let value = try? JSONDecoder().decode(Save.self, from: data) else { return Save() }
        return value
    }()
    @State private var tab = 0
    @State private var message = ""
    @State private var companyPage = 0
    @State private var historyIndex = 0
    var color: Color { Color(red:0.50,green:0.76,blue:1) }
    var extraCost: Int { (save.phone.panelType == "OLED" ? 35 : save.phone.panelType == "LTPO" ? 65 : 0) + (save.phone.charging ?? 20)/3 + (save.phone.wireless == true ? 15 : 0) + (save.phone.zoom ?? 1)*4 + (save.phone.network == "5G" ? 20 : 0) + (save.phone.water == "IP68" ? 18 : 0) }
    var cost: Int { 90 + extraCost + (save.phone.refresh ?? 60)/3 + (save.phone.cameraMP ?? 12)/2 + (save.phone.material == "Титан" ? 65 : 0) + save.phone.ram * 7 + save.phone.storage / 4 + save.phone.battery / 100 + save.phone.cameras * 25 + (save.phone.chip == "K3" ? 100 : save.phone.chip == "K2" ? 50 : 0) }
    var body: some View {
        VStack(spacing: 0) {
            if tab != 2 {
            HStack {
                StudioMark(accent: color, size: 34)
                VStack(alignment: .leading, spacing: 2) {
                    Text("KIKWOX").font(.system(size:10,weight:.semibold)).tracking(2).foregroundStyle(.secondary)
                    Text(["Создание","Редактор ОС","Тест телефона","Компания"][tab]).font(.system(size: 21, weight: .semibold)).lineLimit(1).minimumScaleFactor(0.65)
                }
                Spacer()
                if tab != 1 { Text("$" + save.cash.formatted()).font(.caption.monospacedDigit()).foregroundStyle(.secondary) }
            }.padding(.horizontal, 15).padding(.vertical, 7)
            }
            Group {
                if tab == 0 { CreationWizard(phone: $save.phone, cash: save.cash, cost: cost, test: { tab = 2 }, release: { tab = 3 }) }
                else if tab == 1 { OSDesigner(phone: $save.phone, launch: { tab = 2 }) }
                else if tab == 2 { VirtualPhone(phone: $save.phone, exit: { tab = 1 }) }
                else { company }
            }.frame(maxWidth: .infinity, maxHeight: .infinity)
            if tab != 2 {
            HStack {
                ForEach([0,1,3],id: \.self) { i in
                    Button { withAnimation(.easeInOut(duration: 0.2)) { tab = i } } label: {
                        VStack(spacing: 5) {
                            Image(systemName: ["iphone.gen3","square.grid.2x2","play.rectangle","chart.bar.xaxis"][i]).font(.system(size: 19, weight: .medium)).frame(height: 24)
                            Text(["Телефон","Система","Тест","Студия"][i]).font(.caption2)
                        }.foregroundStyle(tab == i ? color : .gray).frame(maxWidth: .infinity)
                    }.buttonStyle(.plain)
                }
            }.padding(.vertical, 8).studioGlass(22).padding(.horizontal, 15).padding(.bottom, 5)
            }
        }.background { ZStack { Color(red: 0.045, green: 0.06, blue: 0.09); RadialGradient(colors: [color.opacity(0.06), .clear], center: .topTrailing, startRadius: 0, endRadius: 420) }.ignoresSafeArea() }.tint(color)
        .onChange(of: save.phone) { _,_ in persist() }
        .onChange(of: save.cash) { _,_ in persist() }
        .onChange(of: save.released) { _,_ in persist() }
        .alert("Kikwox Studio", isPresented: Binding(get: { !message.isEmpty }, set: { if !$0 { message = "" } })) { Button("OK") { message = "" } } message: { Text(message) }
    }
    func persist() { if let data = try? JSONEncoder().encode(save) { UserDefaults.standard.set(data, forKey: "studio") } }
    var hardware: some View {
        ScrollView {
            VStack(spacing: 16) {
                PhoneScene(phone: save.phone).frame(height: 285).clipShape(RoundedRectangle(cornerRadius: 24))
                Text("Вращай модель пальцем").font(.caption).foregroundStyle(.secondary)
                panel("Идентификация") {
                    TextField("Бренд", text: $save.phone.brand)
                    Divider()
                    TextField("Модель", text: $save.phone.model)
                }
                panel("Корпус и компоненты") {
                    HStack { ForEach(0..<finishes.count) { i in
                        Button { save.phone.body = i } label: {
                            Circle().fill(Color(uiColor: finishes[i])).frame(width: 38, height: 38).overlay(Circle().stroke(save.phone.body == i ? color : .clear, lineWidth: 3))
                        }.buttonStyle(.plain)
                    } }
                    Text("Экран: " + String(format: "%.1f", save.phone.display) + "″")
                    Slider(value: $save.phone.display, in: 5.4...7.2, step: 0.1).tint(color)
                    Picker("Процессор", selection: $save.phone.chip) { ForEach(["K1","K2","K3"], id: \.self) { Text($0) } }.pickerStyle(.segmented)
                    Stepper("RAM: \(save.phone.ram) ГБ", value: $save.phone.ram, in: 4...24, step: 4)
                    Stepper("Память: \(save.phone.storage) ГБ", value: $save.phone.storage, in: 64...1024, step: 64)
                    Stepper("Батарея: \(save.phone.battery) мА·ч", value: $save.phone.battery, in: 2500...8000, step: 500)
                    Stepper("Камеры: \(save.phone.cameras)", value: $save.phone.cameras, in: 1...4)
                }
                panel("Производство") { Text("Себестоимость: $\(cost)").font(.headline) }
            }.padding()
        }.scrollDismissesKeyboard(.interactively)
    }
    var editor: some View {
        ScrollView {
            VStack(spacing: 16) {
                panel("Название системы") { TextField("Название ОС", text: $save.phone.os) }
                panel("Цвет интерфейса") {
                    HStack { ForEach(0..<palette.count) { i in
                        Button { save.phone.accent = i } label: { Circle().fill(palette[i]).frame(width: 36, height: 36).overlay(Circle().stroke(.white, lineWidth: save.phone.accent == i ? 3 : 0)) }.buttonStyle(.plain)
                    } }
                }
                panel("Обои") {
                    HStack { ForEach(0..<wallpapers.count) { i in
                        Button { save.phone.wallpaper = i } label: { RoundedRectangle(cornerRadius: 13).fill(LinearGradient(colors: wallpapers[i], startPoint: .topLeading, endPoint: .bottomTrailing)).frame(height: 105).overlay(RoundedRectangle(cornerRadius: 13).stroke(color, lineWidth: save.phone.wallpaper == i ? 3 : 0)) }.buttonStyle(.plain)
                    } }
                }
                panel("Иконки") { Toggle("Скруглённые иконки", isOn: $save.phone.round).tint(color) }
                Button { withAnimation { tab = 2 } } label: { Label("Запустить виртуальную ОС", systemImage: "play.fill").frame(maxWidth: .infinity).padding().background(color, in: RoundedRectangle(cornerRadius: 16)).foregroundStyle(.black).font(.headline) }
            }.padding()
        }
    }
    var company: some View {
        VStack(spacing: 12) {
            Picker("Раздел", selection: $companyPage) { Text("Обзор").tag(0); Text("Выпуск").tag(1); Text("История").tag(2) }.pickerStyle(.segmented)
            if companyPage == 0 {
                panel("Баланс") {
                    Text("$" + save.cash.formatted()).font(.system(size: 32, weight: .bold)).foregroundStyle(.green).lineLimit(1).minimumScaleFactor(0.6)
                    HStack { VStack(alignment:.leading) { Text("\(save.sold)").font(.title2.bold()); Text("Продано").font(.caption) }; Spacer(); VStack(alignment:.trailing) { Text("\(save.released.count)").font(.title2.bold()); Text("Моделей").font(.caption) } }
                }
                panel("Последняя модель") {
                    Text(save.released.last.map { $0.brand + " " + $0.model } ?? "Пока нет релизов").font(.headline)
                    Button("Перейти к выпуску") { companyPage = 1 }.buttonStyle(.borderedProminent)
                }
            } else if companyPage == 1 {
                panel("Новый релиз") {
                    Text(save.phone.brand + " " + save.phone.model).font(.title2.bold()).lineLimit(1)
                    Stepper("Цена: $\(save.phone.price)", value:$save.phone.price,in:99...2499,step:50)
                    Picker("Партия",selection:Binding(get:{save.phone.batch ?? 100},set:{save.phone.batch = $0})) { ForEach([25,50,100,250,500],id:\.self) { Text("\($0) шт.").tag($0) } }
                    Text("Затраты: $\(cost * (save.phone.batch ?? 100))").font(.subheadline)
                    Text("Прогноз продаж: \(expectedSales) шт.").font(.subheadline)
                    Text("Прогноз прибыли: $\(expectedSales * save.phone.price - cost * (save.phone.batch ?? 100))").font(.caption).foregroundStyle(.secondary)
                    Button("Выпустить модель") { publish() }.buttonStyle(.borderedProminent)
                }
            } else if save.released.isEmpty {
                panel("История") { Text("Выпусти первый смартфон") }
            } else {
                let models = Array(save.released.reversed())
                let current = models[min(historyIndex,models.count-1)]
                panel("Модель \(min(historyIndex,models.count-1)+1) из \(models.count)") {
                    Text(current.brand + " " + current.model).font(.title2.bold()).lineLimit(1)
                    Text("\(current.os) · \(current.ram) ГБ · $\(current.price)")
                    Text("\(current.display, specifier:"%.1f")″ · \(current.refresh ?? 60) Гц · \(current.chip)").font(.caption)
                    Button("Редактировать копию") { var copy = current; copy.id = UUID(); save.phone = copy; tab = 0 }.buttonStyle(.borderedProminent)
                    HStack { Button { historyIndex = max(0,historyIndex-1) } label: { Image(systemName:"chevron.left").frame(width:44,height:36) }; Spacer(); Button { historyIndex = min(models.count-1,historyIndex+1) } label: { Image(systemName:"chevron.right").frame(width:44,height:36) } }
                }
            }
            Spacer(minLength:0)
        }.padding(15)
    }
    var expectedSales: Int {
        let batch = save.phone.batch ?? 100
        let ratio = min(100,max(5,95 + save.phone.ram * 2 + save.phone.cameras * 3 - save.phone.price / 15))
        return batch * ratio / 100
    }
    func publish() {
        let batch = save.phone.batch ?? 100
        guard save.cash >= cost*batch else { message = "Не хватает средств"; return }
        var model = save.phone; model.id = UUID()
        let demand = expectedSales
        save.cash += model.price*demand - cost*batch
        save.sold += demand; save.released.append(model); persist()
        message = "Продано \(demand) из \(batch) устройств"
    }
    func panel<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 15) {
            Text(title.uppercased()).font(.caption.bold()).tracking(1).foregroundStyle(.secondary)
            content()
        }.frame(maxWidth: .infinity, alignment: .leading).padding(18).background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 20))
    }
}
struct PhoneScene: UIViewRepresentable {
    let phone: Phone
    func makeUIView(context: Context) -> SCNView {
        let v = SCNView()
        v.allowsCameraControl = true
        v.autoenablesDefaultLighting = true
        v.antialiasingMode = .multisampling4X
        v.backgroundColor = UIColor(red: 0.08, green: 0.10, blue: 0.15, alpha: 1)
        return v
    }
    func updateUIView(_ view: SCNView, context: Context) {
        let s = SCNScene()
        let root = SCNNode()
        let h = CGFloat(phone.display / 6.1 * 2.8)
        func part(_ w: CGFloat, _ height: CGFloat, _ length: CGFloat, _ radius: CGFloat, _ c: UIColor, _ x: Float, _ y: Float, _ z: Float) {
            let g = SCNBox(width: w, height: height, length: length, chamferRadius: radius)
            g.firstMaterial?.diffuse.contents = c
            g.firstMaterial?.lightingModel = .physicallyBased
            g.firstMaterial?.roughness.contents = 0.32
            let n = SCNNode(geometry: g); n.position = SCNVector3(x,y,z); root.addChildNode(n)
        }
        let depth = CGFloat((phone.thickness ?? 8) / 50)
        part(1.42,h,depth,0.075,finishes[phone.body],0,0,0)
        part(1.32,h-0.1,0.025,0.065,.black,0,0,0.087)
        part(1.24,h-0.22,0.012,0.06,.systemIndigo,0,0,0.103)
        if phone.cutout != "Без выреза" { let width: CGFloat = phone.cutout == "Точка" ? 0.075 : 0.35; part(width,0.075,0.018,0.035,.black,0,Float(h/2)-0.18,0.115) }
        for i in 0..<phone.cameras {
            let g = SCNCylinder(radius: 0.15, height: 0.07)
            g.firstMaterial?.diffuse.contents = UIColor.black
            let n = SCNNode(geometry:g)
            n.eulerAngles.x = .pi/2
            n.position = SCNVector3(-0.43 + Float(i%2)*0.35, Float(h/2)-0.32-Float(i/2)*0.36,-0.11)
            root.addChildNode(n)
        }
        root.eulerAngles = SCNVector3(0.06,-0.23,0)
        s.rootNode.addChildNode(root)
        let camera = SCNNode(); camera.camera = SCNCamera(); camera.position = SCNVector3(0,0,4.35); camera.camera?.fieldOfView = 48; s.rootNode.addChildNode(camera)
        view.scene = s; view.pointOfView = camera
    }
}
struct VirtualPhone: View {
    @Binding var phone: Phone
    var exit: () -> Void
    @State private var active: String?
    @State private var locked = true
    @State private var overlay: String?
    @State private var page = 0
    @State private var recent: [String] = []
    @State private var editing = false
    @State private var query = ""
    @State private var a = "0"
    @State private var expression = ""
    @AppStorage("virtual.contact") private var contact = ""
    @AppStorage("virtual.messages") private var chatLog = ""
    @State private var chatDraft = ""
    @AppStorage("virtual.gallery.count") private var photoCount = 0
    @State private var stored: Double?
    @State private var op = "+"
    @State private var reset = true
    @State private var wifi = true
    @State private var bluetooth = true
    @State private var airplane = false
    @State private var silent = false
    @State private var torch = false
    @State private var brightness = 0.85
    @State private var volume = 0.6
    @State private var timerStart: Date?
    @State private var notifications = ["Добро пожаловать в вашу ОС"]
    @State private var drag: CGFloat = 0
    @State private var calendarDate = Date()
    @AppStorage("virtual.app.order.v2") private var order = ""
    private let apps = VirtualCatalog.names
    private let symbols = VirtualCatalog.symbols
    private let colors = VirtualCatalog.colors
    var accent: Color { palette[phone.accent] }
    var android: Bool { phone.osStyle == "Android" }
    var cols: Int { min(5,max(3,phone.columns ?? (android ? 5 : 4))) }
    var perPage: Int { cols * ((phone.widgets ?? false) ? 3 : 4) }
    var visibleApps: [String] { apps.filter { !(phone.hiddenApps ?? []).contains($0) && (!VirtualCatalog.downloads.contains($0) || (phone.installedApps ?? []).contains($0)) } }
    var dockItems: [String] {
        guard phone.dock ?? true else { return [] }
        return Array((phone.dockApps ?? ["Телефон","Safari","Сообщения","Музыка"]).filter { visibleApps.contains($0) }.prefix(4))
    }
    var ordered: [String] {
        let homeApps = visibleApps.filter { !dockItems.contains($0) }
        let preferred = ["Галерея","Камера","Календарь","Погода","Часы","Заметки","Магазин","Настройки","Калькулятор","Файлы","Контакты"]
        let saved = order.split(separator: "|").map(String.init).filter { homeApps.contains($0) }
        let arranged = preferred.filter { homeApps.contains($0) && !saved.contains($0) }
        return saved + arranged + homeApps.filter { !saved.contains($0) && !arranged.contains($0) }
    }
    var pageCount: Int { max(1,(ordered.count+perPage-1)/perPage) }
    func displayName(_ app:String) -> String { phone.appNames?[app] ?? (app == "Магазин" ? (android ? "Play Store" : "App Store") : app == "Галерея" ? "Фото" : app) }
    func appSymbol(_ app:String) -> String { phone.appSymbols?[app] ?? symbols[apps.firstIndex(of:app) ?? 0] }
    var body: some View {
        VStack(spacing: 5) {
            HStack {
                Button(action: exit) { Label("Студия", systemImage: "chevron.left").font(.caption.weight(.medium)) }
                Spacer()
                Text(phone.os + " " + (phone.osVersion ?? "1.0")).font(.caption).lineLimit(1)
                Spacer()
                Button { animate { locked.toggle(); overlay = nil; active = nil } } label: { Image(systemName: "power").font(.title3).padding(5) }.accessibilityLabel("Блокировка телефона")
                
            }.foregroundStyle(.white.opacity(0.8)).padding(.horizontal, 15).padding(.vertical, 2)
            ZStack {
                RoundedRectangle(cornerRadius: 36).fill(.black)
                screen.padding(2)
            }.padding(.horizontal, 3).padding(.bottom, 2)
        }.background(Color.black).preferredColorScheme(.dark).tint(accent).environment(\.locale, Locale(identifier: "ru_RU"))
    }
    var screen: some View {
        GeometryReader { geo in
            ZStack {
                StudioWallpaper(index:phone.wallpaper)
                if active != nil && !locked { Color.black }
                VStack(spacing: 0) {
                    statusBar
                    ZStack {
                        if locked { lockScreen }
                        else if let app = active { appScreen(app).id(app).transition(.scale(scale: 0.93).combined(with: .opacity)) }
                        else { home.transition(.opacity) }
                    }.frame(maxWidth: .infinity, maxHeight: .infinity)
                    navigationBar
                }
                if brightness < 0.95 { Color.black.opacity((1-brightness)*0.45).allowsHitTesting(false) }
                if let panel = overlay {
                    VStack(spacing: 0) {
                        if panel == "control" { controlCenter }
                        else if panel == "notifications" { notificationCenter }
                        else if panel == "switcher" { switcher }
                        else if panel == "search" || panel == "drawer" { searchPanel }
                        else { help }
                        Spacer(minLength: 0)
                        navigationBar
                    }.background(android ? AnyShapeStyle(Color(red:0.11,green:0.13,blue:0.16)) : AnyShapeStyle(.ultraThinMaterial)).transition(.opacity.combined(with: .move(edge: .top)))
                }
                if (torch || (phone.alwaysOn ?? false)) && overlay == nil && locked { Color.white.opacity(0.08).allowsHitTesting(false) }
            }
            .clipShape(RoundedRectangle(cornerRadius: 33))
            .overlay(RoundedRectangle(cornerRadius: 33).strokeBorder(.black, lineWidth: 2).allowsHitTesting(false))
            .overlay(alignment: .top) { if !android && phone.cutout != "Без выреза" { Capsule().fill(.black).frame(width: 92, height: 23).padding(.top, 8).allowsHitTesting(false) } }
            .simultaneousGesture(DragGesture(minimumDistance: 24).onEnded { v in
                if overlay == nil && !locked && active != nil && v.startLocation.x < 22 && v.translation.width > 70 && abs(v.translation.height) < 70 { goHome() }
            })
            .frame(width: geo.size.width, height: geo.size.height)
        }
    }
    var statusBar: some View {
        HStack(spacing: 0) {
            HStack { Text(Date(), style: .time).font(.system(size: 15, weight: .semibold)); Spacer() }
                .frame(maxWidth: .infinity).contentShape(Rectangle())
                .gesture(DragGesture(minimumDistance: 12).onEnded { v in if v.translation.height > 22 { animate { overlay = android ? "control" : "notifications" } } })
                .onTapGesture { animate { overlay = android ? "control" : "notifications" } }
            Color.clear.frame(width: android ? 14 : 96)
            HStack(spacing: 4) {
                Spacer(minLength: 0)
                Image(systemName: airplane ? "airplane" : "cellularbars")
                if wifi && !airplane { Image(systemName: "wifi") }
                if phone.batteryPercent ?? false { Text("100%").font(.system(size:10,weight:.semibold)) }; Image(systemName: "battery.100")
            }.font(.system(size: 12, weight: .semibold)).frame(maxWidth: .infinity).contentShape(Rectangle())
                .gesture(DragGesture(minimumDistance: 12).onEnded { v in if v.translation.height > 22 { animate { overlay = "control" } } })
                .onTapGesture { animate { overlay = "control" } }
        }.padding(.horizontal, 17).frame(height: 44)
    }
    var lockScreen: some View {
        VStack(spacing: 6) {
            Image(systemName: "lock.fill").padding(.top, 8)
            Text(Date(), style: .date).font(.subheadline.weight(.medium))
            Text(Date(), style: .time).font(.system(size: 79, weight: phone.clockStyle == "Моно" ? .regular : .semibold, design: phone.clockStyle == "Моно" ? .monospaced : .default)).minimumScaleFactor(0.5).lineLimit(1)
            Text(phone.lockMessage ?? phone.os).font(.caption).opacity(0.7)
            Spacer()
            if (phone.lockNotifications ?? true), let n = notifications.last { HStack { Image(systemName: "bell.badge"); Text(n).font(.caption); Spacer() }.padding(13).background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18)) }
            Spacer()
            HStack {
                Button { torch.toggle() } label: { Image(systemName: torch ? "flashlight.on.fill" : "flashlight.off.fill").frame(width: 48, height: 48).background(.ultraThinMaterial, in: Circle()) }
                Spacer()
                Button { open("Камера") } label: { Image(systemName: "camera.fill").frame(width: 48, height: 48).background(.ultraThinMaterial, in: Circle()) }
            }
            Text("Смахните вверх, чтобы открыть").font(.caption).foregroundStyle(.white.opacity(0.85))
        }.padding(20).frame(maxWidth: .infinity, maxHeight: .infinity).contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 20).onEnded { v in if v.translation.height < -45 { unlock() } })
    }
    var home: some View {
        VStack(spacing: 12) {
            if editing { HStack { Spacer(); Button("Готово") { animate { editing = false } }.font(.caption.bold()).padding(8).background(.ultraThinMaterial,in:Capsule()) }.padding(.horizontal,19) }
            TabView(selection: $page) {
                ForEach(0..<pageCount) { p in
                    VStack(spacing: 10) {
                        if p == 0 && (phone.widgets ?? false) {
                            HStack {
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(Date(), style: .date).font(.caption)
                                    Text(Date(), style: .time).font(.system(size: 36, weight: .semibold))
                                    Text("Ваш день").font(.caption2).foregroundStyle(.secondary)
                                }
                                Spacer()
                                Image(systemName: "sun.max.fill").font(.largeTitle).foregroundStyle(.yellow)
                            }.padding(15).modifier(VirtualGlass(enabled: phone.glass ?? true, radius: 22))
                        }
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: cols), spacing: 14) {
                            ForEach(Array(ordered.dropFirst(p*perPage).prefix(perPage)), id: \.self) { app in
                                appIcon(app)
                            }
                        }
                        if editing {
                            Text("Перетаскивай иконки или используй их меню").font(.caption2).multilineTextAlignment(.center)
                        }
                        Spacer(minLength: 0)
                    }.padding(.horizontal, 16).padding(.top, 12).tag(p)
                }
                if !android { libraryPage.tag(pageCount) }
            }.tabViewStyle(.page(indexDisplayMode: .never))
                .simultaneousGesture(DragGesture(minimumDistance: 30).onEnded { v in
                    if abs(v.translation.width) < 45 && !editing { if v.translation.height > 55 { animate { overlay = android ? "control" : "search" } } else if android && v.translation.height < -55 { animate { overlay = "drawer" } } }
                })
            if android {
                Button { animate { overlay = "drawer" } } label: { Image(systemName:"chevron.up").font(.caption).frame(height:25) }.buttonStyle(.plain)
            } else if page < pageCount {
                if pageCount == 1 && !editing && (phone.systemOptions?["Поиск на экране Домой"] ?? true) {
                    Button { animate { overlay = "search" } } label: { Label("Поиск",systemImage:"magnifyingglass").font(.caption2).padding(.horizontal,13).padding(.vertical,6).background(.ultraThinMaterial,in:Capsule()) }.buttonStyle(.plain)
                } else {
                    HStack(spacing:6) { ForEach(0..<pageCount) { p in Circle().fill(.white.opacity(page == p ? 1 : 0.35)).frame(width:6,height:6).onTapGesture { animate { page=p } } } }.frame(height:25)
                }
            }
            if (phone.dock ?? true) && (android || page < pageCount) && !dockItems.isEmpty {
            HStack(spacing: 12) {
                ForEach(dockItems, id: \.self) { app in
                    Button { open(app) } label: { iconGraphic(app, size: 52) }.buttonStyle(.plain)
                }
            }.frame(maxWidth: .infinity).padding(12).modifier(VirtualGlass(enabled: !android && (phone.glass ?? true), radius: 28)).padding(.horizontal, 12)
            }
        }.padding(.bottom, 5)
    }
    var libraryPage: some View {
        VStack(alignment:.leading,spacing:15) {
            Button { animate { overlay = "search" } } label: {
                Label("Библиотека приложений",systemImage:"magnifyingglass").font(.subheadline).frame(maxWidth:.infinity).padding(12).background(.ultraThinMaterial,in:Capsule())
            }.buttonStyle(.plain)
            LazyVGrid(columns:Array(repeating:GridItem(.flexible(),spacing:12),count:2),spacing:14) {
                ForEach(["Основное","Утилиты","Творчество","Игры"],id:\.self) { group in
                    VStack(spacing:6) {
                        LazyVGrid(columns:Array(repeating:GridItem(.flexible(),spacing:8),count:2),spacing:8) {
                            ForEach(libraryItems(group),id:\.self) { app in
                                Button { open(app) } label: { iconGraphic(app,size:40) }.buttonStyle(.plain).accessibilityLabel(displayName(app))
                            }
                        }.padding(9).frame(minHeight:104).background(.ultraThinMaterial,in:RoundedRectangle(cornerRadius:20))
                        Text(group).font(.caption)
                    }
                }
            }
            Spacer(minLength:0)
        }.padding(16)
    }
    func libraryItems(_ group:String)->[String] {
        let list:[String]
        switch group {
        case "Основное": list=["Телефон","Safari","Сообщения","Контакты"]
        case "Утилиты": list=["Настройки","Калькулятор","Часы","Файлы","Календарь","Погода"]
        case "Творчество": list=["Галерея","Камера","Музыка","Заметки"]
        default: list=["Магазин"]+VirtualCatalog.downloads
        }
        return list.filter { visibleApps.contains($0) }
    }
    func iconGraphic(_ app: String, size: CGFloat) -> some View {
        StudioAppIcon(name:app,symbol:appSymbol(app),custom:phone.appSymbols?[app] != nil,style:phone.iconStyle,android:android,rounded:phone.round,accent:accent,size:size)
    }
    func appIcon(_ app: String) -> some View {
        VStack(spacing: 5) {
            iconGraphic(app, size: cols == 5 ? 43 : cols == 3 ? 61 : 54)
            if phone.showLabels ?? true { Text(displayName(app)).font(.system(size: 10,weight:.medium)).lineLimit(1).minimumScaleFactor(0.65) }
        }.frame(maxWidth: .infinity).contentShape(Rectangle())
            .onTapGesture { if !editing { open(app) } }
            .onLongPressGesture(minimumDuration: 0.4) { animate { editing = true } }
            .draggable(app)
            .dropDestination(for: String.self) { items, _ in
                guard let first = items.first, first != app else { return false }
                var list = ordered
                guard let from = list.firstIndex(of: first), let to = list.firstIndex(of: app) else { return false }
                list.swapAt(from, to)
                animate { order = list.joined(separator: "|") }
                return true
            }
            .contextMenu {
                Button { move(app, -1) } label: { Label("Переместить назад", systemImage: "arrow.left") }
                Button { move(app, 1) } label: { Label("Переместить вперёд", systemImage: "arrow.right") }
                Button { open(app) } label: { Label("Открыть", systemImage: "arrow.up.forward.app") }
                if VirtualCatalog.downloads.contains(app) { Button(role:.destructive) { uninstall(app) } label: { Label("Удалить приложение",systemImage:"trash") } }
            }
    }
    func move(_ app: String, _ amount: Int) {
        var list = ordered
        guard let i = list.firstIndex(of: app), list.indices.contains(i+amount) else { return }
        list.swapAt(i, i+amount); animate { order = list.joined(separator: "|") }
    }
    var navigationBar: some View {
        Group {
        if phone.navigationStyle == "3 кнопки" || (android && phone.navigationStyle == nil) {
            HStack { Button { if overlay != nil { animate { overlay = nil } } else { goHome() } } label: { Image(systemName:"chevron.left").frame(maxWidth:.infinity) }; Button { if locked { unlock() } else { goHome() } } label: { Image(systemName:"circle").frame(maxWidth:.infinity) }; Button { if !locked { animate { overlay = "switcher" } } } label: { Image(systemName:"square").frame(maxWidth:.infinity) } }.font(.system(size:17,weight:.medium)).frame(height:36)
        } else {
        VStack {
            Capsule().fill(.white.opacity(0.9)).frame(width: 110, height: 5).offset(y: drag)
        }.frame(maxWidth: .infinity).frame(height: 33).contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 10).onChanged { v in drag = max(-8, min(5,v.translation.height/12)) }.onEnded { v in
                drag = 0
                let x = v.translation.width, y = v.translation.height
                if abs(x) > 40 && abs(x) > abs(y) { cycle(x > 0 ? -1 : 1); return }
                if y < -25 {
                    if overlay != nil { animate { overlay = nil } }
                    else if locked { unlock() }
                    else if abs(v.predictedEndTranslation.height - y) < 65 && y < -75 && !recent.isEmpty { animate { overlay = "switcher" } }
                    else { goHome() }
                }
            })
            .simultaneousGesture(LongPressGesture(minimumDuration: 0.45).onEnded { _ in if !locked && !recent.isEmpty { animate { overlay = "switcher" } } })
            .onTapGesture { if overlay != nil { animate { overlay = nil } } else if locked { unlock() } else { goHome() } }
            .accessibilityLabel("Домой; удерживать для недавних приложений")
        }
        }
    }
    var controlCenter: some View {
        VStack(alignment: .leading, spacing: 14) {
            panelHeader(android ? "Быстрые настройки" : "Пункт управления")
            LazyVGrid(columns: [GridItem(.flexible()),GridItem(.flexible())], spacing: 10) {
                ForEach(phone.controlTiles ?? ["Wi-Fi","Bluetooth","Авиарежим","Без звука"], id: \.self) { tile in
                    switch tile {
                    case "Wi-Fi": toggleTile(tile,"wifi",wifi) { wifi.toggle(); if wifi { airplane = false } }
                    case "Bluetooth": toggleTile(tile,"antenna.radiowaves.left.and.right",bluetooth) { bluetooth.toggle() }
                    case "Авиарежим": toggleTile(tile,"airplane",airplane) { airplane.toggle(); if airplane { wifi=false; bluetooth=false } }
                    default: toggleTile(tile,"bell.slash.fill",silent) { silent.toggle() }
                    }
                }
            }
            VStack(alignment: .leading) {
                Label("Яркость", systemImage: "sun.max.fill").font(.caption)
                Slider(value: $brightness, in: 0.15...1).tint(.yellow)
                Label("Громкость", systemImage: "speaker.wave.2.fill").font(.caption)
                Slider(value: $volume).tint(accent)
            }.padding(15).background(.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 22))
            HStack(spacing: 10) {
                toggleTile("Фонарик", "flashlight.on.fill", torch) { torch.toggle() }
                toggleTile("Блокировка", "lock.fill", locked) { animate { locked = true; active = nil; overlay = nil } }
            }
            if android { if let n = notifications.last { Text(n).font(.caption).padding(10).frame(maxWidth:.infinity,alignment:.leading).background(.white.opacity(0.09),in:RoundedRectangle(cornerRadius:15)) } }; Text("Только внутри виртуальной ОС").font(.caption2).foregroundStyle(.secondary)
        }.padding(16).padding(.top, 26)
    }
    func toggleTile(_ title: String, _ symbol: String, _ on: Bool, _ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 9) {
                Image(systemName: symbol).font(.title2)
                Text(title).font(.caption.bold())
            }.frame(maxWidth: .infinity, alignment: .leading).padding(14).foregroundStyle(on ? Color.black : Color.white)
                .background(on ? accent : Color.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 19))
        }.buttonStyle(.plain)
    }
    func panelHeader(_ title: String) -> some View {
        HStack { Text(title).font(.title2.bold()); Spacer(); Button { animate { overlay = nil } } label: { Image(systemName: "xmark.circle.fill").font(.title2).foregroundStyle(.secondary) } }.contentShape(Rectangle()).gesture(DragGesture(minimumDistance: 15).onEnded { v in if v.translation.height < -25 { animate { overlay = nil } } })
    }
    var notificationCenter: some View {
        VStack(alignment: .leading, spacing: 14) {
            panelHeader("Уведомления")
            Text(Date(), style: .time).font(.system(size: 55, weight: .thin))
            if notifications.isEmpty { Text("Нет новых уведомлений").foregroundStyle(.secondary).padding(.vertical, 20) }
            ForEach(Array(notifications.enumerated()), id: \.offset) { i, n in
                HStack { Image(systemName: "bell.fill"); Text(n).font(.subheadline); Spacer(); Button { if notifications.indices.contains(i) { notifications.remove(at: i) } } label: { Image(systemName: "xmark") } }
                    .padding(14).background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 18))
            }
            Button("Очистить все") { notifications.removeAll() }.font(.caption)
        }.padding(16).padding(.top, 26)
    }
    var searchPanel: some View {
        VStack(spacing: 14) {
            panelHeader(overlay == "drawer" ? "Все приложения" : "Поиск")
            TextField("Название приложения", text: $query).padding(13).background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: 14))
            LazyVGrid(columns:Array(repeating:GridItem(.flexible()),count:3),spacing:12) { ForEach(visibleApps.filter { query.isEmpty || displayName($0).localizedCaseInsensitiveContains(query) }, id: \.self) { app in
                Button { open(app); query = "" } label: { VStack { iconGraphic(app,size:42); Text(displayName(app)).font(.caption).lineLimit(1) } }.buttonStyle(.plain)
            } }
        }.padding(16).padding(.top, 26)
    }
    var switcher: some View {
        VStack(spacing: 18) {
            panelHeader("Недавние приложения")
            if recent.isEmpty { Text("Нет открытых приложений").foregroundStyle(.secondary) }
            else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 14) {
                        ForEach(recent, id: \.self) { app in
                            VStack(spacing: 15) {
                                HStack { iconGraphic(app, size: 30); Text(app).font(.caption.bold()); Spacer(); Button { close(app) } label: { Image(systemName: "xmark.circle.fill") } }
                                Spacer()
                                Image(systemName: symbols[apps.firstIndex(of: app) ?? 0]).font(.system(size: 60)).foregroundStyle(accent)
                                Text(app).font(.headline)
                                Spacer()
                                Text("Свайп вверх — закрыть").font(.caption2).foregroundStyle(.secondary)
                            }.padding(14).frame(width: 205, height: 290).background(Color(red: 0.10, green: 0.12, blue: 0.17), in: RoundedRectangle(cornerRadius: 25))
                                .onTapGesture { open(app) }
                                .gesture(DragGesture(minimumDistance: 25).onEnded { v in if v.translation.height < -55 { close(app) } })
                        }
                    }
                }
            }
        }.padding(16).padding(.top, 26)
    }
    var help: some View {
        VStack(alignment: .leading, spacing: 13) {
            panelHeader("Жесты")
            ForEach(["Вверх на экране блокировки — разблокировать","Вверх от нижней полосы — домой","Медленный длинный свайп вверх или удержание полосы — недавние","Влево / вправо по полосе — переключение приложений","Сверху справа вниз — пункт управления","Сверху слева вниз — уведомления","Вниз на рабочем столе — поиск","Влево / вправо по рабочему столу — страницы","От левого края вправо — назад","Перетаскивание иконок — изменить порядок"], id: \.self) { Text($0).font(.subheadline).frame(maxWidth: .infinity, alignment: .leading) }
        }.padding(16).padding(.top, 26)
    }
    func appScreen(_ app: String) -> some View {
        VStack(spacing: 10) {
            if !["Настройки","Магазин","Крестики-нолики","Камера","Safari","Телефон"].contains(app) { HStack { Text(displayName(app)).font(.title2.bold()); Spacer(); iconGraphic(app, size: 25) }.padding(.horizontal, 16).padding(.vertical, 5) }
            if app == "Заметки" { TextEditor(text: $phone.note).scrollContentBackground(.hidden).padding(10).background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 17)).padding(12) }
            else if app == "Часы" {
                Spacer()
                TimelineView(.periodic(from: .now, by: 1)) { context in
                    VStack(spacing: 18) {
                        Text(context.date.formatted(date: .omitted, time: .standard)).font(.largeTitle.monospacedDigit())
                        Text(timerStart.map { String(format: "%02d:%02d", max(0, Int(context.date.timeIntervalSince($0)))/60, max(0, Int(context.date.timeIntervalSince($0)))%60) } ?? "00:00").font(.largeTitle.monospacedDigit())
                        Button(timerStart == nil ? "Старт секундомера" : "Сброс") { timerStart = timerStart == nil ? .now : nil }.buttonStyle(.borderedProminent).tint(accent)
                    }
                }
                Spacer()
             } else if app == "Настройки" {
                VirtualSettings(phone:$phone,wifi:$wifi,bluetooth:$bluetooth,airplane:$airplane,silent:$silent,brightness:$brightness,volume:$volume,lock:{ animate { locked=true; active=nil } })
            } else if app == "Калькулятор" {
                Spacer()
                Text(expression.isEmpty ? " " : expression).font(.title3.monospacedDigit()).foregroundStyle(.secondary).frame(maxWidth: .infinity, alignment: .trailing).padding(.horizontal)
                Text(a).font(.system(size: 46, weight: .light)).lineLimit(1).minimumScaleFactor(0.4).frame(maxWidth: .infinity, alignment: .trailing).padding(.horizontal)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 8) {
                    ForEach(["C","±","%","÷","7","8","9","×","4","5","6","−","1","2","3","+","⌫","0",".","="], id: \.self) { key in
                        Button { calc(key) } label: { Text(key).font(.title2).frame(maxWidth: .infinity).padding(.vertical, 13).background(["+","−","×","÷","="].contains(key) ? accent.opacity(0.8) : .white.opacity(0.12), in: RoundedRectangle(cornerRadius: 14)) }.buttonStyle(.plain)
                    }
                }.padding(12)
            } else if app == "Контакты" {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Мой контакт").font(.title2.bold())
                    TextField("Имя контакта", text: $contact).padding(13).studioGlass(16)
                    Text(contact.isEmpty ? "Добавьте имя" : contact).font(.headline)
                    Button("Очистить") { contact = "" }
                }.padding(16); Spacer()
            } else if app == "Сообщения" {
                ScrollView { VStack(alignment: .trailing, spacing: 8) {
                    ForEach(Array(chatLog.split(separator: "\n").enumerated()), id: \.offset) { _, line in
                        Text(String(line)).padding(12).background(accent.opacity(0.7), in: RoundedRectangle(cornerRadius: 16))
                    }
                }.frame(maxWidth: .infinity, alignment: .trailing).padding() }
                HStack { TextField("Локальная заметка в чате", text: $chatDraft); Button { if !chatDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { chatLog += chatDraft + "\n"; chatDraft = "" } } label: { Image(systemName: "arrow.up.circle.fill").font(.title) } }.padding(12).studioGlass(20).padding(10)
                Text("Сообщения сохраняются только в симуляторе").font(.caption2).foregroundStyle(.secondary)
            } else if app == "Галерея" {
                ScrollView { LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3)) {
                    ForEach(0..<photoCount, id: \.self) { i in RoundedRectangle(cornerRadius: 10).fill(LinearGradient(colors: wallpapers[i % wallpapers.count], startPoint: .topLeading, endPoint: .bottomTrailing)).frame(height: 75) }
                }.padding() }
                Button("Создать виртуальный снимок") { photoCount = min(60, photoCount + 1) }.buttonStyle(.borderedProminent)
                Button("Очистить галерею") { photoCount = 0 }.font(.caption)
            } else if app == "Погода" {
                Spacer()
                Image(systemName: "cloud.sun.fill").font(.system(size: 65)).foregroundStyle(.yellow)
                Text("21°").font(.system(size: 62, weight: .thin))
                Text("Виртуальный прогноз").font(.headline)
                Text("Игровые данные · не реальная погода").font(.caption).foregroundStyle(.secondary)
                Spacer()
            } else if app == "Календарь" {
                DatePicker("Дата", selection: $calendarDate, displayedComponents: .date).datePickerStyle(.graphical).tint(accent).padding(12); Spacer()
             } else if app == "Магазин" {
                VirtualStore(phone:$phone,open:open,installed:{ name in notifications.append("Установлено: "+name) })
            } else if app == "Крестики-нолики" {
                NoughtsGame(accent:accent)
            } else if app == "Камера" {
                VirtualCamera(count:$photoCount)
            } else if app == "Safari" {
                LocalBrowser()
            } else if app == "Телефон" {
                VirtualDialer()
            } else if app == "2048" {
                MergeGame()
            } else if app == "Файлы" {
                VStack(alignment: .leading, spacing: 12) { Label("Сведения об устройстве", systemImage: "doc.text"); Text("\(phone.brand) \(phone.model)\n\(phone.os)\n\(phone.storage) ГБ").font(.system(.body, design: .monospaced)); Divider(); Label("Заметка", systemImage: "doc"); Text(phone.note.isEmpty ? "Пусто" : phone.note) }.padding(18); Spacer()
            } else {
                Spacer(); Image(systemName: "music.note").font(.system(size: 65)).foregroundStyle(accent); Text("Медиатека пуста").font(.title3); Text("Виртуальный музыкальный раздел").font(.caption).foregroundStyle(.secondary); Spacer()
            }
        }.frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    func animate(_ action: () -> Void) { if phone.motion ?? true { withAnimation(.spring(response: 0.32, dampingFraction: 0.84)) { action() } } else { action() } }
    func unlock() { if phone.haptics ?? true { UISelectionFeedbackGenerator().selectionChanged() }; animate { locked = false; overlay = nil } }
    func goHome() { animate { active = nil; overlay = nil; editing = false; if page >= pageCount { page = 0 } } }
    func open(_ app: String) { guard visibleApps.contains(app) || app == "Камера" else { return }; animate { locked = false; overlay = nil; editing = false; active = app; recent.removeAll { $0 == app }; recent.insert(app, at: 0) } }
    func uninstall(_ app:String) { phone.installedApps = (phone.installedApps ?? []).filter { $0 != app }; close(app); page=min(page,max(0,pageCount-1)) }
    func close(_ app: String) { animate { recent.removeAll { $0 == app }; if active == app { active = nil }; if recent.isEmpty { overlay = nil } } }
    func cycle(_ step: Int) {
        guard !locked, !recent.isEmpty else { return }
        let i = recent.firstIndex(of: active ?? "") ?? (step > 0 ? -1 : 0)
        let next = (i + step + recent.count) % recent.count
        animate { active = recent[next]; overlay = nil }
    }
    func calc(_ key: String) {
        if key == "C" { a = "0"; stored = nil; reset = true; expression = ""; return }
        if key == "⌫" { a = String(a.dropLast()); if a.isEmpty || a == "-" { a = "0" }; return }
        if key == "±" { if let v = Double(a) { a = String(-v) }; return }
        if key == "%" { if let v = Double(a) { a = String(v/100) }; return }
        if key == "." { if reset { a = "0."; reset = false } else if !a.contains(".") { a += "." }; return }
        if ["+","−","×","÷"].contains(key) { stored = Double(a); op = key; expression = a + " " + key; reset = true; return }
        if key == "=" {
            guard let x = stored, let y = Double(a) else { return }
            expression += " " + a + " ="
            if op == "÷" && y == 0 { a = "Ошибка" }
            else { let z = op == "+" ? x+y : op == "−" ? x-y : op == "×" ? x*y : x/y; a = z.formatted(.number.locale(Locale(identifier: "en_US_POSIX")).precision(.fractionLength(0...6)).grouping(.never)) }
            stored = nil; reset = true; return
        }
        a = reset || a == "0" ? key : String((a+key).prefix(12)); reset = false
    }
}
