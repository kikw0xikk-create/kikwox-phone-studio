import SwiftUI
import UIKit

struct OSDesigner: View {
    @Binding var phone: Phone
    let launch: () -> Void
    @State private var section = 0
    @State private var sub = 0
    @State private var app = "Калькулятор"
    @State private var previewLock = false
    private let names = ["База","Дизайн","Экран","Приложения","Жесты"]
    private let icons = ["square.grid.2x2","paintbrush","iphone","app.badge","hand.tap"]
    private let pages = [["Система","Шаблон"],["Иконки","Обои"],["Рабочий","Блокировка"],["Редактор","Док"],["Навигация","Шторка"]]
    private let apps = ["Калькулятор","Заметки","Часы","Настройки","Календарь","Магазин","Музыка","Файлы","Контакты","Сообщения","Галерея","Погода"]
    private let symbols = ["plus.forwardslash.minus","note.text","clock.fill","gearshape.fill","calendar","bag.fill","music.note","folder.fill","person.crop.circle.fill","message.fill","photo.fill","cloud.sun.fill"]
    private let colors: [Color] = [.orange,.yellow,.black,.gray,.red,.blue,.pink,.cyan,.indigo,.green,.purple,.teal]
    var accent: Color { palette[phone.accent] }
    var android: Bool { phone.osStyle == "Android" }
    var body: some View {
        GeometryReader { geo in
            VStack(spacing:8) {
                HStack(spacing:3) {
                    ForEach(0..<5) { i in Button { withAnimation(.easeInOut(duration:0.2)) { section=i; sub=0 } } label: {
                        VStack(spacing:4) { Image(systemName:icons[i]).font(.system(size:17,weight:.semibold)); Text(names[i]).font(.system(size:10,weight:.medium)).lineLimit(1).minimumScaleFactor(0.65) }.foregroundStyle(section == i ? accent : .secondary).frame(maxWidth:.infinity).frame(height:43)
                    }.buttonStyle(.plain) }
                }.studioGlass(17)
                HStack {
                    Text("Живой предпросмотр").font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                    Spacer()
                    Button { previewLock.toggle() } label: { Image(systemName:previewLock ? "lock.fill" : "lock.open").font(.caption).padding(7).studioGlass(10) }.buttonStyle(.plain)
                }
                preview.frame(height:min(192,max(90,geo.size.height*0.31)))
                HStack(spacing:7) { ForEach(0..<2) { i in Button { withAnimation(.easeInOut(duration:0.18)) { sub=i } } label: { Text(pages[section][i]).font(.subheadline.bold()).frame(maxWidth:.infinity).frame(height:35).background(sub == i ? accent.opacity(0.2) : .white.opacity(0.06),in:RoundedRectangle(cornerRadius:12)).foregroundStyle(sub == i ? accent : .secondary) }.buttonStyle(.plain) } }
                VStack(alignment:.leading,spacing:9) {
                    controls
                    Spacer(minLength:0)
                }.padding(12).frame(maxWidth:.infinity,maxHeight:.infinity,alignment:.topLeading).background(.white.opacity(0.05),in:RoundedRectangle(cornerRadius:19))
                Button(action:launch) { HStack { Spacer(); Image(systemName:"play.fill"); Text("Запустить ОС").fontWeight(.semibold); Spacer() }.frame(height:44).background(accent,in:RoundedRectangle(cornerRadius:15)).foregroundStyle(.black) }.buttonStyle(.plain)
            }.padding(.horizontal,13).padding(.vertical,4)
        }
    }
    var preview: some View {
        HStack(spacing:15) {
            GeometryReader { g in
                let h = g.size.height
                ZStack {
                    RoundedRectangle(cornerRadius:19).fill(.black)
                    VStack(spacing:5) {
                        HStack { Text("9:41"); Spacer(); if phone.batteryPercent ?? false { Text("100%") }; Image(systemName:"wifi"); Image(systemName:"battery.100") }.font(.system(size:7,weight:.bold))
                        if previewLock {
                            Spacer(); Text("9:41").font(.system(size:30,weight:phone.clockStyle == "Жирные" ? .bold : .light,design:phone.clockStyle == "Моно" ? .monospaced : .default)); Text(phone.lockMessage ?? phone.os).font(.system(size:8)).lineLimit(1); Spacer()
                        } else {
                            if phone.widgets ?? true { HStack { Text("9:41").font(.system(size:16,weight:.semibold)); Spacer(); Image(systemName:"sun.max.fill").font(.caption).foregroundStyle(.yellow) }.padding(5).background(.white.opacity(0.17),in:RoundedRectangle(cornerRadius:7)) }
                            LazyVGrid(columns:Array(repeating:GridItem(.flexible(),spacing:3),count:min(5,max(3,phone.columns ?? (android ? 5:4)))),spacing:5) {
                                ForEach(Array(apps.filter { !(phone.hiddenApps ?? []).contains($0) }.prefix(8)),id:\.self) { name in miniIcon(name) }
                            }
                            Spacer(minLength:0)
                            if phone.dock ?? true { HStack { ForEach(Array((phone.dockApps ?? ["Сообщения","Музыка","Магазин","Настройки"]).filter { !(phone.hiddenApps ?? []).contains($0) }.prefix(4)),id:\.self) { miniIcon($0) } }.padding(4).background(.white.opacity(0.18),in:RoundedRectangle(cornerRadius:8)) }
                        }
                        Capsule().fill(.white).frame(width:32,height:2)
                    }.padding(7).frame(maxWidth:.infinity,maxHeight:.infinity).background(LinearGradient(colors:wallpapers[phone.wallpaper],startPoint:.topLeading,endPoint:.bottomTrailing),in:RoundedRectangle(cornerRadius:16)).padding(3)
                }.frame(width:h*0.58,height:h).frame(maxWidth:.infinity)
            }.frame(maxWidth:120)
            VStack(alignment:.leading,spacing:7) {
                Text(phone.os).font(.title3.bold()).lineLimit(2)
                Text("v"+(phone.osVersion ?? "1.0")).font(.caption.monospacedDigit()).foregroundStyle(accent)
                Text(android ? "Android · Material" : "iPhone · Glass").font(.caption).foregroundStyle(.secondary)
                Text("Изменения применяются сразу").font(.caption2).foregroundStyle(.secondary)
            }
            Spacer(minLength:0)
        }.padding(8).frame(maxWidth:.infinity).studioGlass(20)
    }
    func miniIcon(_ name:String) -> some View {
        let i=apps.firstIndex(of:name) ?? 0
        return VStack(spacing:2) {
            Image(systemName:phone.appSymbols?[name] ?? symbols[i]).font(.system(size:8,weight:.semibold)).frame(width:17,height:17)
                .foregroundStyle(phone.iconStyle == "Моно" ? accent : .white)
                .background(phone.iconStyle == "Моно" ? accent.opacity(0.2) : colors[i],in:RoundedRectangle(cornerRadius:phone.iconStyle == "Круг" || android ? 10 : 5))
            if phone.showLabels ?? true { Text(phone.appNames?[name] ?? name).font(.system(size:4)).lineLimit(1) }
        }
    }
    @ViewBuilder var controls: some View {
        switch (section,sub) {
        case (0,0):
            field("Название ОС", $phone.os)
            field("Версия", Binding(get:{phone.osVersion ?? "1.0"},set:{phone.osVersion=$0}))
            Text("Сохраняется автоматически").font(.caption2).foregroundStyle(.secondary)
        case (0,1):
            HStack { template("iPhone","iphone.gen3"); template("Android","apps.iphone") }
            Text("Шаблон меняет рабочий стол, панель управления и жесты. Остальное можно настроить.").font(.caption).foregroundStyle(.secondary)
        case (1,0):
            menu("Форма иконок",["Скруглённые","Круг","Моно"],phone.iconStyle ?? "Скруглённые") { phone.iconStyle=$0 }
            menu("Колонки",["3","4","5"],String(phone.columns ?? (android ? 5:4))) { phone.columns=Int($0) }
            Toggle("Подписи",isOn:Binding(get:{phone.showLabels ?? true},set:{phone.showLabels=$0}))
        case (1,1):
            HStack { ForEach(0..<palette.count) { i in Button { phone.accent=i } label: { Circle().fill(palette[i]).frame(width:29,height:29).overlay(Circle().strokeBorder(.white,lineWidth:phone.accent == i ? 3:0)) }.buttonStyle(.plain) } }
            HStack { ForEach(0..<wallpapers.count) { i in Button { phone.wallpaper=i } label: { RoundedRectangle(cornerRadius:9).fill(LinearGradient(colors:wallpapers[i],startPoint:.topLeading,endPoint:.bottomTrailing)).frame(height:45).overlay(RoundedRectangle(cornerRadius:9).strokeBorder(phone.wallpaper == i ? accent : .clear,lineWidth:2)) }.buttonStyle(.plain) } }
            Toggle("Стеклянные панели",isOn:Binding(get:{phone.glass ?? true},set:{phone.glass=$0}))
        case (2,0):
            Toggle("Виджет часов",isOn:Binding(get:{phone.widgets ?? true},set:{phone.widgets=$0}))
            Toggle("Док-панель",isOn:Binding(get:{phone.dock ?? true},set:{phone.dock=$0}))
            Toggle("Процент батареи",isOn:Binding(get:{phone.batteryPercent ?? false},set:{phone.batteryPercent=$0}))
        case (2,1):
            menu("Шрифт часов",["Тонкие","Жирные","Моно"],phone.clockStyle ?? "Тонкие") { phone.clockStyle=$0; previewLock=true }
            field("Текст блокировки",Binding(get:{phone.lockMessage ?? phone.os},set:{phone.lockMessage=$0; previewLock=true}))
            Toggle("Уведомления",isOn:Binding(get:{phone.lockNotifications ?? true},set:{phone.lockNotifications=$0}))
        case (3,0):
            menu("Приложение",apps,app) { app=$0 }
            field("Имя иконки",Binding(get:{phone.appNames?[app] ?? app},set:{var a=phone.appNames ?? [:]; a[app]=$0; phone.appNames=a}))
            HStack { Menu { ForEach(symbols,id:\.self) { sym in Button { var a=phone.appSymbols ?? [:]; a[app]=sym; phone.appSymbols=a } label: { Label(sym,systemImage:sym) } } } label: { Label("Сменить значок",systemImage:"app.dashed").font(.caption) }; Spacer(); Toggle("Скрыть",isOn:Binding(get:{(phone.hiddenApps ?? []).contains(app)},set:{ value in var a=phone.hiddenApps ?? []; a.removeAll{$0 == app}; if value { a.append(app) }; phone.hiddenApps=a })).fixedSize() }
        case (3,1):
            menu("Приложение",apps,app) { app=$0 }
            let dock = phone.dockApps ?? ["Сообщения","Музыка","Магазин","Настройки"]
            Button(dock.contains(app) ? "Убрать из дока" : "Добавить в док") { var a=dock; if a.contains(app) { a.removeAll{$0 == app} } else if a.count<4 { a.append(app) }; phone.dockApps=a }.buttonStyle(.bordered).disabled(!dock.contains(app) && dock.count>=4)
            Text("Док: "+dock.joined(separator:", ")).font(.caption).lineLimit(2)
        case (4,0):
            menu("Навигация",["Жесты","3 кнопки"],phone.navigationStyle ?? (android ? "3 кнопки":"Жесты")) { phone.navigationStyle=$0 }
            Toggle("Анимации",isOn:Binding(get:{phone.motion ?? true},set:{phone.motion=$0}))
            Toggle("Виброотклик",isOn:Binding(get:{phone.haptics ?? true},set:{phone.haptics=$0}))
        default:
            ForEach(["Wi-Fi","Bluetooth","Авиарежим","Без звука"],id:\.self) { tile in
                Toggle(tile,isOn:Binding(get:{(phone.controlTiles ?? ["Wi-Fi","Bluetooth","Авиарежим","Без звука"]).contains(tile)},set:{ v in var a=phone.controlTiles ?? ["Wi-Fi","Bluetooth","Авиарежим","Без звука"]; a.removeAll{$0 == tile}; if v { a.append(tile) }; phone.controlTiles=a })).font(.subheadline)
            }
        }
    }
    func template(_ title:String,_ symbol:String)->some View {
        Button { withAnimation(.spring(response:0.3,dampingFraction:0.8)) { phone.osStyle=title; phone.columns=title == "Android" ? 5:4; phone.iconStyle=title == "Android" ? "Круг":"Скруглённые"; phone.navigationStyle=title == "Android" ? "3 кнопки":"Жесты"; phone.glass=title != "Android" } } label: { VStack(spacing:6) { Image(systemName:symbol).font(.title2); Text(title).font(.subheadline.bold()) }.frame(maxWidth:.infinity).frame(height:62).background((phone.osStyle ?? "iPhone") == title ? accent.opacity(0.24) : .white.opacity(0.08),in:RoundedRectangle(cornerRadius:13)) }.buttonStyle(.plain)
    }
    func field(_ label:String,_ value:Binding<String>)->some View {
        HStack { Text(label).font(.subheadline); Spacer(); TextField(label,text:value).multilineTextAlignment(.trailing).textFieldStyle(.roundedBorder).frame(maxWidth:155) }
    }
    func menu(_ label:String,_ options:[String],_ value:String,_ action:@escaping(String)->Void)->some View {
        HStack { Text(label).font(.subheadline); Spacer(); Menu { ForEach(options,id:\.self) { v in Button(v) { action(v) } } } label: { HStack { Text(value).lineLimit(1); Image(systemName:"chevron.up.chevron.down").font(.caption2) }.font(.subheadline.bold()).padding(8).background(accent.opacity(0.14),in:RoundedRectangle(cornerRadius:9)) } }
    }
}
