import SwiftUI
import UIKit

private struct SettingEntry: Identifiable {
    let title:String
    let icon:String
    let color:Color
    var id:String { title }
}
struct VirtualSettings: View {
    @Binding var phone:Phone
    @Binding var wifi:Bool
    @Binding var bluetooth:Bool
    @Binding var airplane:Bool
    @Binding var silent:Bool
    @Binding var brightness:Double
    @Binding var volume:Double
    let lock:()->Void
    @State private var path:[String]=[]
    @State private var query=""
    private let groups:[[SettingEntry]] = [
        [.init(title:"Авиарежим",icon:"airplane",color:.orange),.init(title:"Wi-Fi",icon:"wifi",color:.blue),.init(title:"Bluetooth",icon:"bluetooth",color:.blue),.init(title:"Сотовая связь",icon:"antenna.radiowaves.left.and.right",color:.green),.init(title:"Режим модема",icon:"personalhotspot",color:.green),.init(title:"Аккумулятор",icon:"battery.100",color:.green)],
        [.init(title:"Основные",icon:"gearshape",color:.gray),.init(title:"Универсальный доступ",icon:"accessibility",color:.blue),.init(title:"Камера",icon:"camera.fill",color:.gray),.init(title:"Пункт управления",icon:"switch.2",color:.gray),.init(title:"Экран и яркость",icon:"sun.max.fill",color:.blue),.init(title:"Экран «Домой» и библиотека приложений",icon:"square.grid.3x3",color:.blue),.init(title:"Поиск",icon:"magnifyingglass",color:.gray),.init(title:"Siri",icon:"sparkles",color:.purple),.init(title:"Режим ожидания",icon:"clock",color:.gray),.init(title:"Обои",icon:"photo",color:.cyan)],
        [.init(title:"Уведомления",icon:"bell.badge.fill",color:.red),.init(title:"Звуки, тактильные сигналы",icon:"speaker.wave.3.fill",color:.pink),.init(title:"Фокусирование",icon:"moon.fill",color:.indigo),.init(title:"Экранное время",icon:"hourglass",color:.purple)],
        [.init(title:"Face ID и код-пароль",icon:"faceid",color:.green),.init(title:"Экстренный вызов — SOS",icon:"sos",color:.red),.init(title:"Конфиденциальность и безопасность",icon:"hand.raised.fill",color:.blue)],
        [.init(title:"Game Center",icon:"gamecontroller.fill",color:.indigo),.init(title:"iCloud",icon:"icloud.fill",color:.blue),.init(title:"Wallet и Apple Pay",icon:"wallet.bifold.fill",color:.gray),.init(title:"Приложения",icon:"square.grid.2x2.fill",color:.blue)]
    ]
    var android:Bool {phone.osStyle=="Android"}
    var osVersion:String {phone.osVersion ?? (android ? "17.0":"27.0")}
    var body:some View {
        VStack(spacing:0) {
            if let current=path.last {
                HStack { Button { _=path.popLast() } label:{Label(path.count>1 ? path[path.count-2]:"Настройки",systemImage:"chevron.left").font(.subheadline).lineLimit(1)};Spacer() }.padding(.horizontal,16).padding(.vertical,9)
                ScrollView {
                    VStack(alignment:.leading,spacing:15) {
                        Text(current).font(.system(size:30,weight:.bold)).fixedSize(horizontal:false,vertical:true)
                        detail(current)
                        Text("Параметры относятся к виртуальной ОС").font(.caption2).foregroundStyle(.secondary)
                    }.padding(16)
                }.scrollIndicators(.hidden)
            } else {
                ScrollView {
                    VStack(alignment:.leading,spacing:17) {
                        Text("Настройки").font(.largeTitle.bold()).padding(.top,5)
                        HStack {Image(systemName:"magnifyingglass");TextField("Поиск",text:$query)}.padding(9).background(Color.white.opacity(0.10),in:RoundedRectangle(cornerRadius:12))
                        if query.isEmpty {
                            block {
                                Button {navigate("Профиль системы")} label: {
                                    HStack(spacing:12){Image(systemName:"person.crop.circle.fill").font(.system(size:48)).foregroundStyle(.gray);VStack(alignment:.leading,spacing:4){Text(phone.brand).font(.headline);Text("Локальный профиль · \(phone.os)").font(.caption).foregroundStyle(.secondary)};Spacer();chevron}.padding(12)
                                }.buttonStyle(.plain)
                            }
                            ForEach(groups.indices,id:\.self){ i in block {ForEach(groups[i]){ item in entry(item);if item.id != groups[i].last?.id {line}}} }
                        } else {
                            block {ForEach(groups.flatMap{$0}.filter{$0.title.localizedCaseInsensitiveContains(query)}){item in entry(item);line}}
                        }
                    }.padding(.horizontal,16).padding(.bottom,16)
                }.scrollIndicators(.hidden).scrollDismissesKeyboard(.interactively)
            }
        }.frame(maxWidth:.infinity,maxHeight:.infinity).foregroundStyle(.white).background(.black)
    }
    var chevron:some View {Image(systemName:"chevron.right").font(.caption.bold()).foregroundStyle(.gray)}
    var line:some View {Divider().overlay(.white.opacity(0.07)).padding(.leading,47)}
    func navigate(_ name:String){withAnimation(.easeInOut(duration:0.18)){path.append(name)}}
    func block<C:View>(@ViewBuilder content:()->C)->some View {VStack(spacing:0){content()}.background(Color(white:0.11),in:RoundedRectangle(cornerRadius:15))}
    private func entry(_ item:SettingEntry)->some View {
        HStack(spacing:12){
            Image(systemName:item.icon).font(.system(size:15,weight:.semibold)).foregroundStyle(.white).frame(width:29,height:29).background(item.color,in:RoundedRectangle(cornerRadius:7))
            if item.title=="Авиарежим" {Toggle(item.title,isOn:$airplane).onChange(of:airplane){_,v in if v {wifi=false;bluetooth=false}}}
            else {
                Button {navigate(item.title)} label:{HStack{Text(item.title).font(.subheadline).foregroundStyle(.white);Spacer(minLength:4);if item.title=="Wi-Fi"{Text(wifi ? "Вкл.":"Выкл.").font(.caption).foregroundStyle(.secondary)};if item.title=="Bluetooth"{Text(bluetooth ? "Вкл.":"Выкл.").font(.caption).foregroundStyle(.secondary)};chevron}.frame(maxWidth:.infinity,alignment:.leading).contentShape(Rectangle())}.buttonStyle(.plain)
            }
        }.padding(.horizontal,12).padding(.vertical,10)
    }
    func link(_ title:String,_ value:String="")->some View {
        Button {navigate(title)} label:{HStack{Text(title).foregroundStyle(.white);Spacer();Text(value).font(.caption).foregroundStyle(.secondary);chevron}.padding(12).contentShape(Rectangle())}.buttonStyle(.plain)
    }
    func row(_ title:String,_ value:String)->some View {HStack{Text(title);Spacer();Text(value).foregroundStyle(.secondary).multilineTextAlignment(.trailing)}.font(.subheadline).padding(12)}
    func toggle(_ title:String,_ b:Binding<Bool>)->some View {Toggle(title,isOn:b).font(.subheadline).tint(.green).padding(.horizontal,12).padding(.vertical,9)}
    func option(_ title:String,defaultValue:Bool=false)->some View {toggle(title,Binding(get:{phone.systemOptions?[title] ?? defaultValue},set:{v in var a=phone.systemOptions ?? [:];a[title]=v;phone.systemOptions=a}))}
    func value(_ title:String,_ choices:[String],_ fallback:String)->some View {
        HStack{Text(title);Spacer();Menu {ForEach(choices,id:\.self){v in Button(v){var a=phone.systemValues ?? [:];a[title]=v;phone.systemValues=a}}} label:{HStack{Text(phone.systemValues?[title] ?? fallback);chevron}.foregroundStyle(.secondary)}}.font(.subheadline).padding(12)
    }
    @ViewBuilder func detail(_ name:String)->some View {
        switch name {
        case "Профиль системы":
            block {row("Имя",phone.brand);line;row("Система",phone.os);line;row("Аккаунт","Локальный")}
        case "Wi-Fi":
            block {toggle("Wi-Fi",$wifi);line;option("Запрос на подключение",defaultValue:true)}
            if wifi {block {row("Виртуальная сеть","Подключено");line;option("Автоподключение",defaultValue:true)}}
        case "Bluetooth":
            block{toggle("Bluetooth",$bluetooth);line;row("Мои устройства","Нет устройств")}
        case "Сотовая связь":
            block{option("Сотовые данные",defaultValue:true);line;value("Голос и данные",["4G","5G","Авто"],"5G");line;option("Роуминг данных")}
        case "Режим модема":
            block{option("Разрешать другим");line;option("Максимальная совместимость")}
        case "Аккумулятор":
            block{row("Уровень заряда","100%");line;toggle("Заряд в процентах",Binding(get:{phone.batteryPercent ?? false},set:{phone.batteryPercent=$0}));line;option("Режим энергосбережения");line;link("Состояние аккумулятора","100%")}
            block{VStack(alignment:.leading,spacing:8){Text("Уровень заряда").font(.headline);ProgressView(value:1).tint(.green);Text("Расчётное состояние устройства").font(.caption).foregroundStyle(.secondary)}.padding(12)}
        case "Состояние аккумулятора":
            block{row("Максимальная ёмкость","100%");line;row("Ёмкость", "\(phone.battery) мА·ч");line;option("Оптимизированная зарядка",defaultValue:true)}
        case "Основные":
            block {link("Об этом устройстве");line;link("Обновление ПО");line;link("Хранилище");line;link("Дата и время");line;link("Язык и регион");line;link("Клавиатура")}
            block{link("Сброс параметров интерфейса")}
        case "Об этом устройстве":
            block {row("Имя",phone.model);line;row("Название ОС",phone.os);line;row("Версия",osVersion);line;row("Модель",phone.brand+" "+phone.model);line;row("Ёмкость","\(phone.storage) ГБ");line;row("Оперативная память","\(phone.ram) ГБ")}
        case "Обновление ПО":
            block {VStack(spacing:9){Image(systemName:"checkmark.circle.fill").font(.largeTitle).foregroundStyle(.green);Text(phone.os+" "+osVersion).font(.headline);Text("Установлена версия проекта").font(.caption);Text("Загрузка настоящей iOS недоступна").font(.caption2).foregroundStyle(.secondary)}.frame(maxWidth:.infinity).padding(18);line;option("Автообновление",defaultValue:true)}
        case "Хранилище":
            block{row("Всего","\(phone.storage) ГБ");line;row("Приложения","\(15+(phone.installedApps ?? []).count)");line;row("Установленные игры","\((phone.installedApps ?? []).count)")}
        case "Дата и время":
            block {option("Автоматически",defaultValue:true);line;option("24-часовой формат",defaultValue:true)}
        case "Язык и регион":
            block{value("Язык",["Русский","English","Deutsch"],"Русский");line;value("Регион",["Россия","Германия","США"],"Россия")}
        case "Клавиатура":
            block{option("Автокоррекция",defaultValue:true);line;option("Автопрописные",defaultValue:true);line;option("Предиктивный набор",defaultValue:true)}
        case "Сброс параметров интерфейса":
            block {Button("Сбросить параметры симулятора",role:.destructive){phone.systemOptions=nil;phone.systemValues=nil;phone.iconStyle=nil;phone.hiddenApps=nil;phone.appNames=nil;phone.appSymbols=nil;phone.dockApps=nil;phone.columns=nil;phone.wallpaper=0;phone.accent=0;phone.batteryPercent=false;phone.glass=true;phone.motion=true}.padding(12)}
        case "Экран и яркость":
            block {VStack(alignment:.leading){Text("Яркость").font(.subheadline);Slider(value:$brightness,in:0.15...1).tint(.white)}.padding(12);line;value("Оформление",["Тёмное"],"Тёмное");line;option("True Tone",defaultValue:true);line;link("Night Shift");line;value("Автоблокировка",["30 секунд","1 минута","5 минут","Никогда"],"1 минута");line;toggle("Всегда включённый дисплей",Binding(get:{phone.alwaysOn ?? false},set:{phone.alwaysOn=$0}))}
        case "Night Shift":
            block{option("По расписанию");line;option("Включено вручную")}
        case "Обои":
            block {HStack{ForEach(0..<wallpapers.count){i in Button {phone.wallpaper=i} label:{RoundedRectangle(cornerRadius:12).fill(LinearGradient(colors:wallpapers[i],startPoint:.topLeading,endPoint:.bottomTrailing)).frame(height:100).overlay(RoundedRectangle(cornerRadius:12).strokeBorder(phone.wallpaper==i ? Color.blue:.clear,lineWidth:3))}.buttonStyle(.plain)}}.padding(12)}
        case "Экран «Домой» и библиотека приложений":
            block{toggle("Подписи приложений",Binding(get:{phone.showLabels ?? true},set:{phone.showLabels=$0}));line;toggle("Виджеты",Binding(get:{phone.widgets ?? false},set:{phone.widgets=$0}));line;toggle("Док-панель",Binding(get:{phone.dock ?? true},set:{phone.dock=$0}));line;option("Поиск на экране Домой",defaultValue:true)}
        case "Пункт управления":
            block {option("Доступ в приложениях",defaultValue:true);line;ForEach(["Wi-Fi","Bluetooth","Авиарежим","Без звука"],id:\.self){tile in toggle(tile,Binding(get:{(phone.controlTiles ?? ["Wi-Fi","Bluetooth","Авиарежим","Без звука"]).contains(tile)},set:{v in var a=phone.controlTiles ?? ["Wi-Fi","Bluetooth","Авиарежим","Без звука"];a.removeAll{$0==tile};if v{a.append(tile)};phone.controlTiles=a}));line}}
        case "Звуки, тактильные сигналы":
            block{toggle("Без звука",$silent);line;VStack(alignment:.leading){Text("Рингтон и уведомления");Slider(value:$volume)}.padding(12);line;toggle("Системные тактильные сигналы",Binding(get:{phone.haptics ?? true},set:{phone.haptics=$0}));line;option("Звук блокировки",defaultValue:true);line;option("Звуки клавиатуры",defaultValue:true)}
        case "Универсальный доступ":
            block{link("Дисплей и размер текста");line;link("Движение");line;option("AssistiveTouch")}
        case "Дисплей и размер текста":
            block{option("Жирный шрифт");line;option("Увеличение контраста");line;option("Уменьшение прозрачности")}
        case "Движение":
            block{toggle("Анимации",Binding(get:{phone.motion ?? true},set:{phone.motion=$0}))}
        case "Уведомления":
            block{toggle("На экране блокировки",Binding(get:{phone.lockNotifications ?? true},set:{phone.lockNotifications=$0}));line;value("Показ миниатюр",["Всегда","При разблокировке","Никогда"],"Всегда");line;option("Сводка уведомлений")}
        case "Фокусирование":
            block{option("Не беспокоить");line;option("Сон");line;option("Личное");line;option("Работа")}
        case "Face ID и код-пароль":
            block{row("Биометрия","Недоступна");line;Button("Заблокировать виртуальный экран",action:lock).padding(12)}
            Text("Без ввода настоящего пароля или биометрических данных").font(.caption).foregroundStyle(.secondary)
        case "Экстренный вызов — SOS":
            block{row("Вызовы","Недоступны в симуляторе")}
        case "Конфиденциальность и безопасность":
            block{option("Службы геолокации");line;option("Отслеживание");line;row("Доступ к реальным данным","Нет")}
        case "Приложения":
            block{ForEach(VirtualCatalog.names.filter{!VirtualCatalog.downloads.contains($0)||(phone.installedApps ?? []).contains($0)},id:\.self){app in link(app);line}}
        case "Камера":
            block{value("Запись видео",["1080p","4K"],"1080p");line;option("Сетка");line;option("Уровень")}
        case "Поиск":
            block{option("Поиск на экране Домой",defaultValue:true);line;option("Предложения",defaultValue:true)}
        case "Siri":
            block{row("Голосовой помощник","Не подключён");line;option("Предложения")}
        case "Режим ожидания":
            block{option("Режим ожидания");line;option("Ночной режим")}
        case "Экранное время":
            block{row("Статистика","Не измеряется");line;row("Лимиты реального устройства","Недоступны")}
        case "iCloud","Wallet и Apple Pay","Game Center":
            block{row("Сервис","Не подключён");line;row("Режим","Локальная имитация")}
        default:
            block {option("Уведомления: "+name,defaultValue:true);line;row("Приложение","Виртуальное")}
        }
    }
}
