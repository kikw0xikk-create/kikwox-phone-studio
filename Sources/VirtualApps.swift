import SwiftUI
import UIKit

enum VirtualCatalog {
    static let names = ["Калькулятор","Заметки","Часы","Настройки","Календарь","Магазин","Музыка","Файлы","Контакты","Сообщения","Галерея","Погода","Телефон","Safari","Камера","Крестики-нолики","2048"]
    static let symbols = ["plus.forwardslash.minus","note.text","clock.fill","gearshape.fill","calendar","a.square","music.note","folder.fill","person.crop.circle.fill","message.fill","photo.fill","cloud.sun.fill","phone.fill","safari.fill","camera.fill","grid","square.grid.2x2.fill"]
    static let colors: [Color] = [.orange,.yellow,.black,.gray,.red,.blue,.pink,.cyan,.indigo,.green,.purple,.teal,.green,.blue,.gray,.indigo,.orange]
    static let downloads = ["Крестики-нолики","2048"]
}
struct VirtualStore: View {
    @Binding var phone:Phone
    let open:(String)->Void
    let installed:(String)->Void
    @State private var tab=0
    @State private var query=""
    @State private var downloading:Set<String>=[]
    var body:some View {
        VStack(spacing:0) {
            ScrollView {
                VStack(alignment:.leading,spacing:16) {
                    Text(["Сегодня","Игры","Поиск"][tab]).font(.largeTitle.bold())
                    if tab==2 { TextField("Игры и приложения",text:$query).padding(12).background(.white.opacity(0.1),in:RoundedRectangle(cornerRadius:12)) }
                    if tab==0 {
                        VStack(alignment:.leading,spacing:8) { Text("ИГРА ДНЯ").font(.caption.bold()); Text("Крестики-нолики").font(.title.bold()); HStack { Spacer(); Image(systemName:"grid").font(.system(size:80,weight:.thin)); Spacer() }; Text("Сыграйте партию прямо в вашей ОС").font(.subheadline) }.padding(18).frame(maxWidth:.infinity,alignment:.leading).background(LinearGradient(colors:[.indigo,.purple,.black],startPoint:.topLeading,endPoint:.bottomTrailing),in:RoundedRectangle(cornerRadius:23))
                    }
                    ForEach(VirtualCatalog.downloads.filter { tab != 2 || query.isEmpty || $0.localizedCaseInsensitiveContains(query) },id:\.self) { name in
                        HStack(spacing:12) {
                            Image(systemName:name=="2048" ? "square.grid.2x2.fill":"grid").font(.system(size:30,weight:.bold)).frame(width:61,height:61).background(name=="2048" ? Color.orange : Color.indigo,in:RoundedRectangle(cornerRadius:14))
                            VStack(alignment:.leading,spacing:4) { Text(name).font(.headline); Text(name=="2048" ? "Головоломка":"Настольная игра").font(.caption).foregroundStyle(.secondary) }
                            Spacer()
                            Button { if (phone.installedApps ?? []).contains(name) { open(name) } else { install(name) } } label: {
                                if downloading.contains(name) { ProgressView().tint(.blue).frame(width:68,height:34) } else { Text((phone.installedApps ?? []).contains(name) ? "Открыть":"Загрузить").font(.caption.bold()).foregroundStyle(.blue).padding(.horizontal,12).frame(height:34).background(.white.opacity(0.11),in:Capsule()) }
                            }.buttonStyle(.plain).disabled(downloading.contains(name))
                        }.padding(.vertical,5)
                        Divider()
                    }
                    Text("Внутренний каталог симулятора · бесплатно · без аккаунта").font(.caption2).foregroundStyle(.secondary)
                }.padding(16)
            }.scrollIndicators(.hidden)
            HStack { ForEach(0..<3) { i in Button { tab=i } label: { VStack(spacing:4) { Image(systemName:["doc.text.image","gamecontroller.fill","magnifyingglass"][i]).font(.title3); Text(["Сегодня","Игры","Поиск"][i]).font(.caption2) }.foregroundStyle(tab==i ? .blue : .gray).frame(maxWidth:.infinity).padding(.vertical,8) }.buttonStyle(.plain) } }.background(.ultraThinMaterial,in:Capsule()).padding(8)
        }
    }
    func install(_ name:String) {
        guard !downloading.contains(name) else { return }
        downloading.insert(name)
        DispatchQueue.main.asyncAfter(deadline:.now()+0.85) {
            var a=phone.installedApps ?? []
            if !a.contains(name) { a.append(name); phone.installedApps=a; installed(name) }
            downloading.remove(name)
        }
    }
}
struct NoughtsGame:View {
    let accent:Color
    @State private var board=Array(repeating:"",count:9)
    @State private var turn="X"
    @State private var cpu=true
    @State private var scores=[0,0,0]
    var winner:String? {
        for line in [[0,1,2],[3,4,5],[6,7,8],[0,3,6],[1,4,7],[2,5,8],[0,4,8],[2,4,6]] { if !board[line[0]].isEmpty && board[line[0]]==board[line[1]] && board[line[1]]==board[line[2]] { return board[line[0]] } }
        return board.contains("") ? nil : "Ничья"
    }
    var body:some View {
        VStack(spacing:18) {
            Text("Крестики-нолики").font(.title.bold())
            Picker("Режим",selection:$cpu) { Text("С ботом").tag(true); Text("Вдвоём").tag(false) }.pickerStyle(.segmented).onChange(of:cpu) { _,_ in reset() }
            HStack { Text("X: \(scores[0])"); Spacer(); Text("Ничьи: \(scores[2])"); Spacer(); Text("O: \(scores[1])") }.font(.caption.monospacedDigit())
            Text(winner.map{$0=="Ничья" ? $0 : "Победил "+$0} ?? "Ход: "+turn).font(.title3.bold())
            LazyVGrid(columns:Array(repeating:GridItem(.flexible(),spacing:8),count:3),spacing:8) {
                ForEach(0..<9) { i in Button { play(i) } label: { RoundedRectangle(cornerRadius:17).fill(.white.opacity(0.09)).aspectRatio(1,contentMode:.fit).overlay(Text(board[i]).font(.system(size:45,weight:.bold,design:.rounded)).foregroundStyle(board[i]=="X" ? accent : .orange)) }.buttonStyle(.plain).disabled(!board[i].isEmpty || winner != nil) }
            }
            Button("Новая партия",action:reset).buttonStyle(.borderedProminent).tint(accent)
            Spacer(minLength:0)
        }.padding(20)
    }
    func move(_ i:Int) { guard board[i].isEmpty,winner==nil else{return}; board[i]=turn; if let w=winner { scores[w=="X" ? 0:w=="O" ? 1:2]+=1 }; turn=turn=="X" ? "O":"X" }
    func play(_ i:Int) { move(i); if cpu && winner==nil && turn=="O", let i=board.indices.filter({board[$0].isEmpty}).randomElement() { move(i) } }
    func reset(){board=Array(repeating:"",count:9);turn="X"}
}
struct MergeGame: View {
    @State private var grid=Array(repeating:0,count:16)
    @State private var score=0
    @State private var over=false
    var body:some View {
        VStack(spacing:15) {
            HStack { Text("2048").font(.largeTitle.bold()); Spacer(); Text("Очки: \(score)").font(.headline) }
            Text(over ? "Ходов больше нет" : "Смахивай в любую сторону").font(.subheadline)
            LazyVGrid(columns:Array(repeating:GridItem(.flexible(),spacing:6),count:4),spacing:6) { ForEach(0..<16) { i in RoundedRectangle(cornerRadius:10).fill(grid[i]==0 ? Color.white.opacity(0.08):Color.orange.opacity(min(1,0.25+Double(grid[i])/64))).aspectRatio(1,contentMode:.fit).overlay(Text(grid[i]==0 ? "":String(grid[i])).font(.title2.bold()).minimumScaleFactor(0.5)) } }.gesture(DragGesture(minimumDistance:15).onEnded{v in shift(horizontal:abs(v.translation.width)>abs(v.translation.height),reverse:abs(v.translation.width)>abs(v.translation.height) ? v.translation.width>0:v.translation.height>0)})
            Button("Новая игра"){reset()}.buttonStyle(.borderedProminent)
            Spacer()
        }.padding(16).onAppear { if grid.allSatisfy({$0==0}) { reset() } }
    }
    func reset(){grid=Array(repeating:0,count:16);score=0;over=false;spawn();spawn()}
    func spawn(){if let i=grid.indices.filter({grid[$0]==0}).randomElement(){grid[i]=2}}
    func shift(horizontal:Bool,reverse:Bool){
        guard !over else{return};let old=grid
        for line in 0..<4 {
            var ids=(0..<4).map{horizontal ? line*4+$0:$0*4+line};if reverse{ids.reverse()}
            let vals=ids.map{grid[$0]}.filter{$0 != 0};var result:[Int]=[];var j=0
            while j<vals.count { if j+1<vals.count && vals[j]==vals[j+1]{let v=vals[j]*2;result.append(v);score+=v;j+=2}else{result.append(vals[j]);j+=1} }
            while result.count<4{result.append(0)};for k in 0..<4{grid[ids[k]]=result[k]}
        }
        if old != grid {spawn()}
        over = !hasAvailableMove()
    }
    private func hasAvailableMove() -> Bool {
        if grid.contains(0) { return true }
        for i in 0..<16 {
            if i % 4 < 3 {
                if grid[i] == grid[i+1] { return true }
            }
            if i < 12 {
                if grid[i] == grid[i+4] { return true }
            }
        }
        return false
    }
}
struct VirtualCamera:View {
    @Binding var count:Int
    @State private var flash=false
    @State private var front=false
    @State private var mode="Фото"
    var body:some View {
        VStack(spacing:12) {
            HStack { Button { flash.toggle() } label:{Image(systemName:flash ? "bolt.fill":"bolt.slash.fill")};Spacer();Text("Виртуальная камера").font(.caption);Spacer();Button {front.toggle()} label:{Image(systemName:"camera.rotate")} }.padding(12)
            ZStack { LinearGradient(colors:front ? [.purple,.black]:[.blue,.green,.black],startPoint:.topLeading,endPoint:.bottomTrailing); Image(systemName:"viewfinder").font(.system(size:80,weight:.thin)).foregroundStyle(.white.opacity(0.5)) }.clipShape(RoundedRectangle(cornerRadius:13))
            Picker("Режим",selection:$mode){Text("Фото").tag("Фото");Text("Портрет").tag("Портрет")}.pickerStyle(.segmented)
            HStack { Text("\(count)").frame(width:50);Spacer();Button { count=min(60,count+1) } label:{Circle().fill(.white).frame(width:60,height:60).padding(4).overlay(Circle().strokeBorder(.white,lineWidth:2))}.buttonStyle(.plain);Spacer();Image(systemName:"camera.rotate").frame(width:50).onTapGesture{front.toggle()} }.padding(12)
        }.padding(12)
    }
}
struct LocalBrowser:View {
    @State private var query=""
    @State private var pages:[String]=[]
    var body:some View {
        VStack(alignment:.leading,spacing:18) {
            Text("Стартовая страница").font(.largeTitle.bold())
            Text("Избранное").font(.headline)
            HStack { ForEach(["Новости","Студия","Игры"],id:\.self) { name in Button { pages.append(name) } label:{VStack {Image(systemName:"globe").font(.title2).frame(width:54,height:54).background(.blue,in:RoundedRectangle(cornerRadius:12));Text(name).font(.caption)}}.buttonStyle(.plain) } }
            if let last=pages.last { Text(last).font(.title2);Text("Локальная страница симулятора. Интернет не подключён.").font(.caption) }
            Spacer()
            HStack{Button { if !pages.isEmpty{pages.removeLast()} } label:{Image(systemName:"chevron.left")};TextField("Поиск или адрес",text:$query).onSubmit{if !query.isEmpty{pages.append(query);query=""}};Button { if !query.isEmpty{pages.append(query);query=""} } label:{Image(systemName:"arrow.right.circle.fill")}}.padding(12).studioGlass(20)
        }.padding(16)
    }
}
struct VirtualDialer:View {
    @State private var digits=""
    var body:some View {
        VStack(spacing:14) {
            Spacer(); Text(digits.isEmpty ? "Номер":digits).font(.largeTitle.monospacedDigit()).lineLimit(1).minimumScaleFactor(0.4)
            LazyVGrid(columns:Array(repeating:GridItem(.flexible()),count:3),spacing:13){ForEach(["1","2","3","4","5","6","7","8","9","*","0","#"],id:\.self){n in Button {if digits.count<20{digits+=n}} label:{Text(n).font(.title).frame(width:65,height:65).background(.white.opacity(0.12),in:Circle())}.buttonStyle(.plain)}}
            Button {digits=""} label:{Label("Очистить",systemImage:"delete.left")}.font(.subheadline)
            Text("Виртуальная клавиатура · реальные звонки недоступны").font(.caption2).foregroundStyle(.secondary)
            Spacer()
        }.padding(12)
    }
}
