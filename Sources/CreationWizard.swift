import SwiftUI
import UIKit

extension View {
    @ViewBuilder func studioGlass(_ radius: CGFloat = 24) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            self.glassEffect(in: .rect(cornerRadius: radius))
        } else {
            self.background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: radius))
                .overlay(RoundedRectangle(cornerRadius: radius).strokeBorder(.white.opacity(0.14), lineWidth: 1).allowsHitTesting(false))
        }
        #else
        self.background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: radius))
            .overlay(RoundedRectangle(cornerRadius: radius).strokeBorder(.white.opacity(0.14), lineWidth: 1).allowsHitTesting(false))
        #endif
    }
}

struct StudioMark: View {
    var accent: Color
    var size: CGFloat
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius:size*0.28).fill(LinearGradient(colors:[accent.opacity(0.8),.indigo.opacity(0.35),.black.opacity(0.2)],startPoint:.topLeading,endPoint:.bottomTrailing))
            Image(systemName:"iphone.gen3").font(.system(size:size*0.49,weight:.semibold)).foregroundStyle(.white)
            RoundedRectangle(cornerRadius:size*0.28).strokeBorder(LinearGradient(colors:[.white.opacity(0.7),.clear,.white.opacity(0.22)],startPoint:.topLeading,endPoint:.bottomTrailing),lineWidth:1)
        }.frame(width:size,height:size).studioGlass(size*0.28).accessibilityLabel("Kikwox Phone Studio")
    }
}
struct CreationWizard: View {
    @Binding var phone: Phone
    let cash: Int
    let cost: Int
    let test: () -> Void
    let release: () -> Void
    var systemOnly = false
    @AppStorage("creation.stage.v3") private var stage = 0
    @State private var page = 0
    @State private var tested = false
    @State private var running = false
    @State private var reveal = false
    @State private var testProgress = 0.0
    private let names = ["Идея","Корпус","Экран","Железо","Камеры","Система","Тесты","Релиз"]
    private let icons = ["lightbulb.fill","iphone.gen3","rectangle.inset.filled","cpu.fill","camera.aperture","square.grid.2x2.fill","gauge.with.dots.needle.67percent","sparkles"]
    private let pages = [["Бренд","Рынок"],["Материал","Защита"],["Панель","Детали"],["Чип","Питание","Связь"],["Модули","Видео"],["Стиль","Экран","Эффекты"],["Тесты","Итоги"],["Показ","Цена"]]
    var index: Int { systemOnly ? 5 : min(7,max(0,stage)) }
    var sub: Int { min(page,pages[index].count-1) }
    var accent: Color { palette[phone.accent] }
    var performance: Int { min(100,30+phone.ram*2+(phone.chip == "K3" ? 30 : phone.chip == "K2" ? 18 : 6)+(phone.refresh ?? 60)/10) }
    var autonomy: Int { max(3,phone.battery/(phone.refresh == 120 ? 420 : phone.panelType == "LTPO" ? 280 : 320)) }
    var body: some View {
        GeometryReader { geo in
            VStack(spacing: 8) {
                if !systemOnly { steps }
                HStack {
                    Text(names[index]).font(.system(size:25,weight:.bold,design:.rounded))
                    Spacer()
                    Text("$\(cost)/шт.").font(.caption.monospacedDigit()).foregroundStyle(.secondary)
                }
                HStack(spacing:6) {
                    ForEach(Array(pages[index].enumerated()),id:\.offset) { i,name in
                        Button { changePage(i) } label: { Text(name).font(.subheadline.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.75).frame(maxWidth:.infinity).frame(height:38).background(sub == i ? accent.opacity(0.25) : .white.opacity(0.06),in:RoundedRectangle(cornerRadius:13)).foregroundStyle(sub == i ? accent : .secondary) }.buttonStyle(.plain)
                    }
                }
                VStack(spacing: 9) {
                    if [1,2,4,7].contains(index) && sub == 0 {
                        ZStack {
                            PhoneScene(phone:phone).clipShape(RoundedRectangle(cornerRadius:20))
                                .scaleEffect(index == 7 && !reveal ? 0.82 : 1)
                                .opacity(index == 7 && !reveal ? 0.5 : 1)
                            if index == 7 { VStack { Spacer(); Button { withAnimation(.spring(response:0.7,dampingFraction:0.7)) { reveal.toggle() } } label: { Label(reveal ? "Повторить" : "Презентация",systemImage:"sparkles").font(.caption.bold()).padding(8).studioGlass(14) }.buttonStyle(.plain) }.padding(7) }
                        }.frame(height:min(180,max(82,geo.size.height*0.29))).clipped()
                    }
                    content
                    Spacer(minLength:0)
                }.padding(12).frame(maxWidth:.infinity,maxHeight:.infinity,alignment:.topLeading).background(.white.opacity(0.045),in:RoundedRectangle(cornerRadius:23))
                    .overlay(RoundedRectangle(cornerRadius:23).strokeBorder(.white.opacity(0.12),lineWidth:1).allowsHitTesting(false))
                    .id("\(index)-\(sub)").transition(.opacity.combined(with:.offset(x:10)))
                footer
            }.padding(.horizontal,13).padding(.vertical,4)
        }.onChange(of:phone) { _,_ in if !running { tested = false; testProgress = 0 } }
        .onChange(of:index) { _,_ in page = 0 }
    }
    var steps: some View {
        HStack(spacing:4) {
            ForEach(0..<8) { i in
                Button { navigate(i) } label: {
                    VStack(spacing:5) {
                        Image(systemName:icons[i]).font(.system(size:15,weight:.semibold))
                        Capsule().fill(i <= index ? accent : .white.opacity(0.14)).frame(height:3)
                    }.foregroundStyle(i == index ? accent : .secondary).frame(maxWidth:.infinity).frame(height:39).contentShape(Rectangle())
                }.buttonStyle(.plain).accessibilityLabel(names[i])
            }
        }
    }
    @ViewBuilder var content: some View {
        switch (index,sub) {
        case (0,0):
            field("Бренд",text:$phone.brand)
            field("Модель",text:$phone.model)
            field("Слоган",text:Binding(get:{phone.slogan ?? ""},set:{phone.slogan=$0}))
            info("Бюджет","$\(cash.formatted())")
        case (0,_):
            choice("Сегмент",["Бюджетный","Флагман","Игровой","Камерофон"],phone.segment ?? "Флагман") { phone.segment=$0 }
            info("Цена устройства","$\(phone.price)")
            info("Себестоимость","$\(cost)")
        case (1,0):
            choice("Материал",["Алюминий","Стекло","Титан"],phone.material ?? "Алюминий") { phone.material=$0 }
            HStack(spacing:10) { ForEach(0..<finishes.count) { i in Button { phone.body=i } label: { Circle().fill(Color(uiColor:finishes[i])).frame(width:36,height:36).overlay(Circle().strokeBorder(phone.body == i ? accent : .white.opacity(0.15),lineWidth:2)) }.buttonStyle(.plain) } }
        case (1,_):
            info("Толщина",String(format:"%.1f мм",phone.thickness ?? 8))
            Slider(value:Binding(get:{phone.thickness ?? 8},set:{phone.thickness=$0}),in:6...10,step:0.2)
            choice("Защита корпуса",["Нет","IP54","IP68"],phone.water ?? "Нет") { phone.water=$0 }
            info("Материал",phone.material ?? "Алюминий")
        case (2,0):
            choice("Технология",["LCD","OLED","LTPO"],phone.panelType ?? "LCD") { phone.panelType=$0 }
            info("Диагональ",String(format:"%.1f″",phone.display))
            Slider(value:$phone.display,in:5.4...7.2,step:0.1)
        case (2,_):
            choice("Герцовка",["60","90","120"],String(phone.refresh ?? 60)) { phone.refresh=Int($0) }
            choice("Разрешение",["HD+","FHD+","QHD+"],phone.resolution ?? "FHD+") { phone.resolution=$0 }
            choice("Вырез",["Островок","Точка","Без выреза"],phone.cutout ?? "Островок") { phone.cutout=$0 }
            Stepper("Яркость: \(phone.peakNits ?? 800) нит",value:Binding(get:{phone.peakNits ?? 800},set:{phone.peakNits=$0}),in:400...2400,step:200)
        case (3,0):
            choice("Чип",["K1","K2","K3"],phone.chip) { phone.chip=$0 }
            Stepper("RAM · \(phone.ram) ГБ",value:$phone.ram,in:4...24,step:4)
            Stepper("Память · \(phone.storage) ГБ",value:$phone.storage,in:64...1024,step:64)
            metric("Производительность",performance)
        case (3,1):
            Stepper("Батарея · \(phone.battery) мА·ч",value:$phone.battery,in:2500...8000,step:500)
            choice("Зарядка, Вт",["20","45","80","120"],String(phone.charging ?? 20)) { phone.charging=Int($0) }
            Toggle("Беспроводная зарядка",isOn:Binding(get:{phone.wireless ?? false},set:{phone.wireless=$0}))
            info("Автономность (игра)","\(autonomy) ч")
        case (3,_):
            choice("Мобильная сеть",["4G","5G"],phone.network ?? "4G") { phone.network=$0 }
            info("Подключения","Wi-Fi · Bluetooth")
            info("Себестоимость","$\(cost)")
        case (4,0):
            Stepper("Камеры: \(phone.cameras)",value:$phone.cameras,in:1...4)
            choice("Разрешение, МП",["12","48","108","200"],String(phone.cameraMP ?? 12)) { phone.cameraMP=Int($0) }
        case (4,_):
            choice("Оптический зум",["1","2","3","5"],String(phone.zoom ?? 1)) { phone.zoom=Int($0) }
            choice("Видео",["1080p","4K","8K"],phone.video ?? "1080p") { phone.video=$0 }
            Toggle("Ночной режим",isOn:Binding(get:{phone.nightMode ?? false},set:{phone.nightMode=$0}))
        case (5,0):
            field("Название ОС",text:$phone.os)
            HStack(spacing:9) { ForEach(0..<palette.count) { i in Button { phone.accent=i } label: { Circle().fill(palette[i]).frame(width:31,height:31).overlay(Circle().strokeBorder(.white,lineWidth:phone.accent == i ? 3 : 0)) }.buttonStyle(.plain) } }
            HStack(spacing:7) { ForEach(0..<wallpapers.count) { i in Button { phone.wallpaper=i } label: { RoundedRectangle(cornerRadius:10).fill(LinearGradient(colors:wallpapers[i],startPoint:.topLeading,endPoint:.bottomTrailing)).frame(height:54).overlay(RoundedRectangle(cornerRadius:10).strokeBorder(phone.wallpaper == i ? accent : .clear,lineWidth:2)) }.buttonStyle(.plain) } }
            Toggle("Круглые иконки",isOn:$phone.round)
        case (5,1):
            Toggle("Always-On Display",isOn:Binding(get:{phone.alwaysOn ?? false},set:{phone.alwaysOn=$0}))
            Toggle("Виджет рабочего стола",isOn:Binding(get:{phone.widgets ?? true},set:{phone.widgets=$0}))
            Toggle("Док-панель",isOn:Binding(get:{phone.dock ?? true},set:{phone.dock=$0}))
        case (5,_):
            Toggle("Стеклянный стиль ОС",isOn:Binding(get:{phone.glass ?? true},set:{phone.glass=$0}))
            Toggle("Анимации ОС",isOn:Binding(get:{phone.motion ?? true},set:{phone.motion=$0}))
            Toggle("Тактильный отклик",isOn:Binding(get:{phone.haptics ?? true},set:{phone.haptics=$0}))
        case (6,0):
            Text("Игровая диагностика").font(.headline)
            ProgressView(value:testProgress).tint(accent)
            Button(running ? "Тестирование…" : tested ? "Повторить тесты" : "Запустить тесты") { runTests() }.buttonStyle(.borderedProminent).disabled(running)
            Text("Оценки рассчитываются из компонентов").font(.caption).foregroundStyle(.secondary)
        case (6,_):
            if tested {
                metric("Производительность",performance)
                metric("Автономность",min(100,autonomy*5))
                metric("Тепловой запас",max(0,100-performance/2))
            } else { Text("Сначала запусти тест на соседней вкладке").font(.subheadline) }
        case (7,0):
            Text(phone.brand+" "+phone.model).font(.title2.bold()).lineLimit(1).minimumScaleFactor(0.6)
            Text(phone.slogan?.isEmpty == false ? phone.slogan! : "Создано для нового поколения").font(.caption).lineLimit(2)
            Text("\(phone.display, specifier:"%.1f")″ · \(phone.chip) · \(phone.ram) ГБ").font(.caption)
        default:
            Stepper("Цена: $\(phone.price)",value:$phone.price,in:99...2499,step:50)
            choice("Партия",["25","50","100","250","500"],String(phone.batch ?? 100)) { phone.batch=Int($0) }
            info("Затраты","$\(cost*(phone.batch ?? 100))")
        }
    }
    var footer: some View {
        HStack(spacing:8) {
            if !systemOnly {
                Button { if sub > 0 { changePage(sub-1) } else { navigate(index-1) } } label: { Image(systemName:"chevron.left").frame(width:44,height:44).studioGlass(15) }.buttonStyle(.plain).disabled(index == 0 && sub == 0)
            }
            Button { if systemOnly { test() } else if sub+1 < pages[index].count { changePage(sub+1) } else if index == 7 { release() } else { navigate(index+1) } } label: {
                HStack { Spacer(); Text(systemOnly ? "Запустить ОС" : index == 7 && sub == pages[index].count-1 ? "К выпуску" : "Дальше").font(.headline); Spacer(); Image(systemName:"arrow.right") }.padding(.horizontal,14).frame(height:44).background(accent.opacity(0.78),in:RoundedRectangle(cornerRadius:16)).foregroundStyle(.black)
            }.buttonStyle(.plain)
            if index == 5 && !systemOnly { Button(action:test) { Image(systemName:"play.fill").frame(width:44,height:44).studioGlass(15) }.buttonStyle(.plain) }
        }
    }
    func field(_ title:String,text:Binding<String>)->some View {
        VStack(alignment:.leading,spacing:4) { Text(title).font(.caption).foregroundStyle(.secondary); TextField(title,text:text).textFieldStyle(.roundedBorder) }
    }
    func info(_ title:String,_ value:String)->some View {
        HStack { Text(title).foregroundStyle(.secondary); Spacer(); Text(value).fontWeight(.semibold).lineLimit(1).minimumScaleFactor(0.65) }.font(.subheadline)
    }
    func choice(_ label:String,_ values:[String],_ selected:String,_ action:@escaping(String)->Void)->some View {
        HStack {
            Text(label).font(.subheadline).lineLimit(1)
            Spacer()
            Menu { ForEach(values,id:\.self) { v in Button { action(v) } label: { if selected == v { Label(v,systemImage:"checkmark") } else { Text(v) } } } } label: { HStack(spacing:5) { Text(selected).lineLimit(1); Image(systemName:"chevron.up.chevron.down").font(.caption2) }.font(.subheadline.bold()).padding(.horizontal,10).frame(height:38).background(accent.opacity(0.13),in:RoundedRectangle(cornerRadius:12)) }
        }
    }
    func metric(_ title:String,_ value:Int)->some View {
        VStack(alignment:.leading,spacing:4) { info(title,"\(value)/100"); ProgressView(value:Double(value),total:100).tint(accent) }
    }
    func navigate(_ n:Int) {
        guard (0..<8).contains(n),!systemOnly else { return }
        if phone.haptics ?? true { UISelectionFeedbackGenerator().selectionChanged() }
        withAnimation(.easeInOut(duration:0.24)) { stage=n; page=0 }
    }
    func changePage(_ n:Int) {
        guard pages[index].indices.contains(n) else { return }
        withAnimation(.easeInOut(duration:0.2)) { page=n }
    }
    func runTests() {
        guard !running else { return }
        running=true; tested=false; testProgress=0
        withAnimation(.easeInOut(duration:1.2)) { testProgress=1 }
        DispatchQueue.main.asyncAfter(deadline:.now()+1.25) { running=false; tested=true; if index == 6 { changePage(1) } }
    }
}
struct VirtualGlass: ViewModifier {
    let enabled: Bool
    let radius: CGFloat
    @ViewBuilder func body(content: Content) -> some View {
        if enabled { content.studioGlass(radius) }
        else { content.background(.white.opacity(0.12), in: RoundedRectangle(cornerRadius: radius)) }
    }
}
