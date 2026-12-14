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
struct CreationWizard: View {
    @Binding var phone: Phone
    let cash: Int
    let cost: Int
    let test: () -> Void
    let release: () -> Void
    @AppStorage("creation.stage.v3") private var stage = 0
    @State private var direction = 1
    @State private var testProgress = 0.0
    @State private var tested = false
    @State private var reveal = false
    @State private var assembled = false
    private let names = ["Идея","Корпус","Экран","Железо","Камеры","Система","Тесты","Релиз"]
    private let icons = ["lightbulb.fill","iphone.gen3","rectangle.inset.filled","cpu.fill","camera.aperture","square.grid.2x2.fill","gauge.with.dots.needle.67percent","sparkles"]
    var index: Int { min(7,max(0,stage)) }
    var accent: Color { palette[phone.accent] }
    var performance: Int { min(100, 30 + phone.ram * 2 + (phone.chip == "K3" ? 30 : phone.chip == "K2" ? 18 : 6) + (phone.refresh ?? 60)/10) }
    var autonomy: Int { max(3, phone.battery / (phone.refresh == 120 ? 420 : 320)) }
    var body: some View {
        VStack(spacing: 10) {
            progressHeader
            ScrollView {
                VStack(alignment: .leading, spacing: 15) {
                    hero
                    stageContent
                }.id(index)
                .transition(.asymmetric(insertion: .move(edge: direction > 0 ? .trailing : .leading).combined(with: .opacity), removal: .opacity))
                .padding(.horizontal, 15).padding(.vertical, 8)
            }.scrollIndicators(.hidden).scrollDismissesKeyboard(.interactively)
            footer
        }.onChange(of: phone) { _,_ in tested = false; testProgress = 0 }
    }
    var progressHeader: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack { Text("ПРОЕКТ / \(String(format: "%02d", index+1))").font(.caption2.bold()).tracking(2).foregroundStyle(accent); Spacer(); Text("\(index+1) из 8").font(.caption.monospacedDigit()).foregroundStyle(.secondary) }
            HStack(spacing: 5) { ForEach(0..<8) { i in
                Button { navigate(i) } label: { Capsule().fill(i <= index ? accent : .white.opacity(0.13)).frame(height: 5).frame(height: 22).contentShape(Rectangle()) }.buttonStyle(.plain).accessibilityLabel(names[i])
            } }
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) { ForEach(0..<8) { i in
                    Button { navigate(i) } label: { Label(names[i],systemImage: icons[i]).font(.caption.weight(.semibold)).padding(.horizontal, 11).padding(.vertical, 9).background(i == index ? accent.opacity(0.22) : .white.opacity(0.05), in: Capsule()).foregroundStyle(i == index ? accent : .secondary) }.buttonStyle(.plain)
                } }
            }
        }.padding(.horizontal, 16)
    }
    var hero: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(names[index]).font(.system(size: 33, weight: .bold, design: .rounded)).lineLimit(1).minimumScaleFactor(0.7)
            Text(["Задай характер будущего устройства","Создай узнаваемый силуэт","Выбери дисплей и плавность","Собери мощное и сбалансированное устройство","Настрой фотосистему","Спроектируй интерфейс своей ОС","Проверь игровые показатели","Представь устройство миру"][index]).font(.subheadline).foregroundStyle(.secondary)
            if [1,2,4,7].contains(index) {
                ZStack {
                    RadialGradient(colors: [accent.opacity(0.28), .clear], center: .center, startRadius: 5, endRadius: 160)
                    PhoneScene(phone: phone).frame(height: index == 7 ? 300 : 245).clipShape(RoundedRectangle(cornerRadius: 26))
                        .scaleEffect(index == 7 && !reveal ? 0.76 : 1)
                        .opacity(index == 7 && !reveal ? 0.48 : 1)
                    if index == 1 && !assembled {
                        VStack { Spacer(); Button { withAnimation(.spring(response: 0.6,dampingFraction: 0.72)) { assembled = true } } label: { Label("Собрать корпус", systemImage: "square.stack.3d.up").padding(10).studioGlass(18) }.buttonStyle(.plain) }.padding(12)
                    }
                }.frame(height: index == 7 ? 300 : 245).studioGlass(28)
                if index == 7 { Button { withAnimation(.spring(response: 0.8,dampingFraction: 0.68)) { reveal.toggle() } } label: { Label(reveal ? "Повторить презентацию" : "Показать смартфон",systemImage: "sparkles").frame(maxWidth: .infinity).padding(13).studioGlass(20) }.buttonStyle(.plain) }
            } else {
                HStack(spacing: 15) {
                    Image(systemName: icons[index]).font(.system(size: 40, weight: .light)).foregroundStyle(accent).frame(width: 72,height: 72).studioGlass(22)
                    VStack(alignment: .leading, spacing: 6) { Text(phone.brand + " " + phone.model).font(.title3.bold()).lineLimit(1); Text("$\(cost) / устройство").font(.caption.monospacedDigit()).foregroundStyle(.secondary) }
                    Spacer()
                }.padding(15).studioGlass(24)
            }
        }
    }
    @ViewBuilder var stageContent: some View {
        switch index {
        case 0:
            card("Название и позиционирование") {
                TextField("Бренд", text: $phone.brand).textFieldStyle(.roundedBorder)
                TextField("Название модели", text: $phone.model).textFieldStyle(.roundedBorder)
                TextField("Слоган", text: Binding(get: { phone.slogan ?? "" }, set: { phone.slogan = $0 })).textFieldStyle(.roundedBorder)
                chips(["Бюджетный","Флагман","Игровой","Камерофон"], selected: phone.segment ?? "Флагман") { phone.segment = $0 }
                Text("Бюджет студии: $\(cash.formatted())").font(.caption).foregroundStyle(.secondary)
            }
        case 1:
            card("Материалы и цвет") {
                chips(["Алюминий","Стекло","Титан"], selected: phone.material ?? "Алюминий") { phone.material = $0 }
                HStack { ForEach(0..<finishes.count) { i in Button { withAnimation(.spring()) { phone.body = i } } label: { Circle().fill(Color(uiColor: finishes[i])).frame(width: 40,height: 40).overlay(Circle().strokeBorder(phone.body == i ? accent : .white.opacity(0.12),lineWidth: 3)) }.buttonStyle(.plain) } }
                Text("Толщина: \(String(format:"%.1f",phone.thickness ?? 8)) мм")
                Slider(value: Binding(get: { phone.thickness ?? 8 }, set: { phone.thickness = $0 }),in: 6...10,step: 0.2)
            }
        case 2:
            card("Дисплей") {
                Text("\(String(format:"%.1f",phone.display)) дюйма").font(.title2.bold())
                Slider(value: $phone.display,in: 5.4...7.2,step: 0.1)
                chips(["60 Гц","90 Гц","120 Гц"], selected: "\(phone.refresh ?? 60) Гц") { phone.refresh = Int($0.split(separator:" ").first ?? "60") ?? 60 }
                Toggle("Always-On Display",isOn: Binding(get: { phone.alwaysOn ?? false },set: { phone.alwaysOn = $0 }))
            }
        case 3:
            card("Компоненты") {
                chips(["K1","K2","K3"],selected: phone.chip) { phone.chip = $0 }
                Stepper("RAM · \(phone.ram) ГБ",value:$phone.ram,in:4...24,step:4)
                Stepper("Память · \(phone.storage) ГБ",value:$phone.storage,in:64...1024,step:64)
                Stepper("Батарея · \(phone.battery) мА·ч",value:$phone.battery,in:2500...8000,step:500)
                metric("Производительность",performance)
                Text("Игровая оценка автономности: \(autonomy) ч").font(.caption)
            }
        case 4:
            card("Модули камеры") {
                Stepper("Количество: \(phone.cameras)",value:$phone.cameras,in:1...4)
                chips(["12 МП","48 МП","108 МП","200 МП"],selected:"\(phone.cameraMP ?? 12) МП") { phone.cameraMP = Int($0.split(separator:" ").first ?? "12") ?? 12 }
                Text("Основная камера · виртуальные характеристики").font(.caption).foregroundStyle(.secondary)
            }
        case 5:
            card("Настройки интерфейса") {
                TextField("Название ОС",text:$phone.os).textFieldStyle(.roundedBorder)
                HStack { ForEach(0..<palette.count) { i in Button { phone.accent = i } label: { Circle().fill(palette[i]).frame(width:34,height:34).overlay(Circle().strokeBorder(.white,lineWidth:phone.accent == i ? 3 : 0)) }.buttonStyle(.plain) } }
                HStack { ForEach(0..<wallpapers.count) { i in Button { phone.wallpaper = i } label: { RoundedRectangle(cornerRadius:12).fill(LinearGradient(colors:wallpapers[i],startPoint:.topLeading,endPoint:.bottomTrailing)).frame(height:65).overlay(RoundedRectangle(cornerRadius:12).strokeBorder(phone.wallpaper == i ? accent : .clear,lineWidth:2)) }.buttonStyle(.plain) } }
                Toggle("Скруглённые иконки",isOn:$phone.round)
                Toggle("Liquid Glass в ОС",isOn:Binding(get:{phone.glass ?? true},set:{phone.glass = $0}))
                Toggle("Тактильный отклик",isOn:Binding(get:{phone.haptics ?? true},set:{phone.haptics = $0}))
                Button(action:test) { Label("Открыть эмулятор",systemImage:"play.fill").frame(maxWidth:.infinity).padding(10) }.buttonStyle(.borderedProminent)
            }
        case 6:
            card("Лаборатория") {
                ProgressView(value:testProgress).tint(accent)
                if tested {
                    metric("Производительность",performance)
                    metric("Энергоэффективность",min(100,autonomy*5))
                    metric("Тепловой запас",max(0,100-performance/2))
                    Text("Расчётные игровые оценки, не измерения реального устройства").font(.caption2).foregroundStyle(.secondary)
                }
                Button(tested ? "Повторить тесты" : "Запустить тесты") { runTests() }.buttonStyle(.borderedProminent)
            }
        default:
            card("Презентация") {
                Text(phone.slogan?.isEmpty == false ? phone.slogan! : "Создано для нового поколения").font(.headline)
                Text("\(phone.display, specifier:"%.1f")″ · \(phone.refresh ?? 60) Гц · \(phone.chip) · \(phone.ram) ГБ")
                Stepper("Цена: $\(phone.price)",value:$phone.price,in:99...2499,step:50)
                Text("Партия 100 устройств: $\(cost*100)").font(.caption).foregroundStyle(.secondary)
                Button(action:release) { Label("Перейти к выпуску",systemImage:"arrow.up.right").frame(maxWidth:.infinity).padding(9) }.buttonStyle(.borderedProminent)
            }
        }
    }
    var footer: some View {
        HStack(spacing:10) {
            Button { navigate(index-1) } label: { Image(systemName:"chevron.left").font(.headline).frame(width:48,height:48).studioGlass(19) }.buttonStyle(.plain).disabled(index == 0).opacity(index == 0 ? 0.4 : 1)
            Button { if index == 7 { release() } else { navigate(index+1) } } label: {
                HStack { Spacer(); Text(index == 7 ? "К выпуску" : "Дальше").font(.headline); Spacer(); Image(systemName:"arrow.right") }.padding(.horizontal,16).frame(height:48).background(accent.opacity(0.8),in:RoundedRectangle(cornerRadius:19)).foregroundStyle(.black)
            }.buttonStyle(.plain)
        }.padding(.horizontal,15).padding(.bottom,5)
    }
    func card<C:View>(_ title:String,@ViewBuilder content:()->C)->some View {
        VStack(alignment:.leading,spacing:15) { Text(title).font(.headline); content() }.padding(17).frame(maxWidth:.infinity,alignment:.leading).studioGlass(25)
    }
    func chips(_ values:[String],selected:String,action:@escaping(String)->Void)->some View {
        LazyVGrid(columns:[GridItem(.flexible()),GridItem(.flexible())],spacing:9) {
            ForEach(values,id:\.self) { v in Button { withAnimation(.spring(response:0.3,dampingFraction:0.8)) { action(v) } } label: { HStack { Text(v).font(.subheadline.bold()); Spacer(); if selected == v { Image(systemName:"checkmark.circle.fill") } }.padding(12).frame(maxWidth:.infinity).background(selected == v ? accent.opacity(0.24) : .white.opacity(0.07),in:RoundedRectangle(cornerRadius:14)).foregroundStyle(selected == v ? accent : .white) }.buttonStyle(.plain) }
        }
    }
    func metric(_ title:String,_ value:Int)->some View {
        VStack(alignment:.leading,spacing:6) { HStack { Text(title).font(.caption); Spacer(); Text("\(value)/100").font(.caption.monospacedDigit()) }; ProgressView(value:Double(value),total:100).tint(accent) }
    }
    func navigate(_ next:Int) {
        guard (0..<8).contains(next),next != index else { return }
        direction = next > index ? 1 : -1
        if phone.haptics ?? true { UISelectionFeedbackGenerator().selectionChanged() }
        withAnimation(.spring(response:0.36,dampingFraction:0.84)) { stage = next }
    }
    func runTests() {
        tested = false; testProgress = 0
        withAnimation(.easeInOut(duration:1.2)) { testProgress = 1 }
        DispatchQueue.main.asyncAfter(deadline:.now()+1.25) { tested = true }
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
