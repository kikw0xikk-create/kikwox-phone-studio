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
}
struct Save: Codable {
    var phone = Phone()
    var released: [Phone] = []
    var cash = 100000
    var sold = 0
}
let palette: [Color] = [.cyan,.purple,.green,.orange,.pink,.blue]
let finishes: [UIColor] = [.darkGray,.systemGray,.systemBlue,.systemPurple,.systemGreen]
let wallpapers: [[Color]] = [[.indigo,.black],[.cyan,.blue],[.pink,.purple],[.orange,.black]]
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
    var color: Color { palette[save.phone.accent] }
    var cost: Int { 90 + save.phone.ram * 7 + save.phone.storage / 4 + save.phone.battery / 100 + save.phone.cameras * 25 + (save.phone.chip == "K3" ? 100 : save.phone.chip == "K2" ? 50 : 0) }
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading) {
                    Text("KIKWOX / STUDIO").font(.caption.bold()).tracking(3).foregroundStyle(color)
                    Text(["Конструктор","Редактор ОС","Тест телефона","Компания"][tab]).font(.largeTitle.bold())
                }
                Spacer()
                Text("$" + save.cash.formatted()).font(.caption.monospacedDigit()).foregroundStyle(.green)
            }.padding()
            Group {
                if tab == 0 { hardware }
                else if tab == 1 { editor }
                else if tab == 2 { VirtualPhone(phone: $save.phone).padding() }
                else { company }
            }.frame(maxWidth: .infinity, maxHeight: .infinity)
            HStack {
                ForEach(0..<4) { i in
                    Button { withAnimation(.easeInOut(duration: 0.2)) { tab = i } } label: {
                        VStack(spacing: 5) {
                            Image(systemName: ["iphone.gen3","square.grid.2x2","play.rectangle","chart.bar.xaxis"][i]).font(.title3)
                            Text(["Телефон","Система","Тест","Студия"][i]).font(.caption2)
                        }.foregroundStyle(tab == i ? color : .gray).frame(maxWidth: .infinity)
                    }.buttonStyle(.plain)
                }
            }.padding(.vertical, 12).background(.ultraThinMaterial)
        }.background(Color(red: 0.045, green: 0.06, blue: 0.09))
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
        ScrollView {
            VStack(spacing: 16) {
                panel("Показатели") {
                    Text("$" + save.cash.formatted()).font(.largeTitle.bold()).foregroundStyle(.green)
                    Text("Продано: \(save.sold) устройств")
                    Text("Выпущено моделей: \(save.released.count)")
                }
                panel("Новый релиз") {
                    Text(save.phone.brand + " " + save.phone.model).font(.title2.bold())
                    Stepper("Цена: $\(save.phone.price)", value: $save.phone.price, in: 99...2499, step: 50)
                    Text("Тестовая партия: 100 шт. · затраты $\(cost * 100)").font(.caption).foregroundStyle(.secondary)
                    Button("Выпустить модель") {
                        guard save.cash >= cost * 100 else { message = "Не хватает средств"; return }
                        var phone = save.phone
                        phone.id = UUID()
                        let demand = min(100, max(5, 95 + phone.ram * 2 + phone.cameras * 3 - phone.price / 15))
                        save.cash += phone.price * demand - cost * 100
                        save.sold += demand
                        save.released.append(phone)
                        persist()
                        message = "Продано \(demand) из 100 устройств"
                    }.buttonStyle(.borderedProminent).tint(color)
                }
                ForEach(save.released.reversed()) { p in
                    panel(p.brand + " " + p.model) { Text("\(p.os) · \(p.ram) ГБ · $\(p.price)") }
                }
            }.padding()
        }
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
        part(1.42,h,0.16,0.075,finishes[phone.body],0,0,0)
        part(1.32,h-0.1,0.025,0.065,.black,0,0,0.087)
        part(1.24,h-0.22,0.012,0.06,.systemIndigo,0,0,0.103)
        part(0.35,0.075,0.018,0.035,.black,0,Float(h/2)-0.18,0.115)
        for i in 0..<phone.cameras {
            let g = SCNCylinder(radius: 0.15, height: 0.07)
            g.firstMaterial?.diffuse.contents = UIColor.black
            let n = SCNNode(geometry:g)
            n.eulerAngles.x = .pi/2
            n.position = SCNVector3(-0.43 + Float(i%2)*0.35, Float(h/2)-0.32-Float(i/2)*0.36,-0.11)
            root.addChildNode(n)
        }
        root.eulerAngles = SCNVector3(0.10,-0.45,0)
        s.rootNode.addChildNode(root)
        let camera = SCNNode(); camera.camera = SCNCamera(); camera.position = SCNVector3(0,0,5.7); s.rootNode.addChildNode(camera)
        view.scene = s; view.pointOfView = camera
    }
}
struct VirtualPhone: View {
    @Binding var phone: Phone
    @State private var active: String? = nil
    @State private var locked = true
    @State private var a = "0"
    @State private var stored: Double? = nil
    @State private var op = "+"
    @State private var reset = true
    var accent: Color { palette[phone.accent] }
    var body: some View {
        VStack(spacing: 12) {
            HStack { Text(phone.os).font(.caption.bold()); Spacer(); Image(systemName: "wifi"); Image(systemName: "battery.100") }.font(.caption)
            if locked {
                Spacer()
                Text(Date(), style: .time).font(.system(size: 60, weight: .thin))
                Text(Date(), style: .date).font(.headline)
                Spacer()
                Button("Разблокировать") { withAnimation { locked = false } }.buttonStyle(.borderedProminent).tint(accent)
            } else if let app = active {
                HStack { Button { active = nil } label: { Image(systemName: "chevron.left") }; Spacer(); Text(app).font(.headline); Spacer() }
                if app == "Заметки" { TextEditor(text: $phone.note).scrollContentBackground(.hidden).padding(8).background(.black.opacity(0.3), in: RoundedRectangle(cornerRadius: 14)) }
                else if app == "Часы" { Spacer(); TimelineView(.periodic(from: .now, by: 1)) { context in Text(context.date.formatted(date: .omitted, time: .standard)).font(.largeTitle.monospacedDigit()) }; Spacer() }
                else if app == "Настройки" {
                    VStack(alignment: .leading, spacing: 18) { Text(phone.brand + " " + phone.model).font(.title2.bold()); Text(phone.os); Text("RAM: \(phone.ram) ГБ"); Text("Память: \(phone.storage) ГБ"); Text("Батарея: \(phone.battery) мА·ч"); Toggle("Круглые иконки", isOn: $phone.round) }.padding()
                    Spacer()
                } else {
                    Spacer()
                    Text(a).font(.system(size: 40)).lineLimit(1).minimumScaleFactor(0.4).frame(maxWidth: .infinity, alignment: .trailing)
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 7) {
                        ForEach(["7","8","9","÷","4","5","6","×","1","2","3","−","C","0","=","+"], id: \.self) { key in
                            Button { calc(key) } label: { Text(key).font(.title2).frame(maxWidth: .infinity).padding(.vertical, 10).background(.white.opacity(0.15), in: RoundedRectangle(cornerRadius: 13)) }.buttonStyle(.plain)
                        }
                    }
                }
            } else {
                Text("Приложения").font(.title2.bold()).frame(maxWidth: .infinity, alignment: .leading).padding(.top)
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 22) {
                    ForEach(Array(zip(["Калькулятор","Заметки","Часы","Настройки"], ["plus.forwardslash.minus","note.text","clock","gearshape"])), id: \.0) { item in
                        Button { withAnimation { active = item.0 } } label: {
                            VStack { Image(systemName: item.1).font(.title).frame(width: 58, height: 58).background(accent.gradient, in: RoundedRectangle(cornerRadius: phone.round ? 19 : 5)); Text(item.0).font(.caption) }
                        }.buttonStyle(.plain)
                    }
                }
                Spacer()
                Button { locked = true } label: { Image(systemName: "lock.fill").padding() }
            }
            Capsule().fill(.white).frame(width: 95,height: 4).padding(.top, 5).onTapGesture { active = nil }
        }.padding(16).background(LinearGradient(colors: wallpapers[phone.wallpaper], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 36)).overlay(RoundedRectangle(cornerRadius: 36).stroke(.gray.opacity(0.65),lineWidth: 5)).padding(4)
    }
    func calc(_ key: String) {
        if key == "C" { a = "0"; stored = nil; reset = true; return }
        if ["+","−","×","÷"].contains(key) { stored = Double(a); op = key; reset = true; return }
        if key == "=" {
            guard let x = stored, let y = Double(a) else { return }
            if op == "÷" && y == 0 { a = "Ошибка" }
            else { let z = op == "+" ? x+y : op == "−" ? x-y : op == "×" ? x*y : x/y; a = z.formatted(.number.precision(.fractionLength(0...6)).grouping(.never)) }
            stored = nil; reset = true; return
        }
        a = reset || a == "0" ? key : String((a+key).prefix(12)); reset = false
    }
}
