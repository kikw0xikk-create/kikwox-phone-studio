import SwiftUI

struct StudioWallpaper: View {
    let index:Int
    private var tones:[Color] { wallpapers[max(0,min(index,wallpapers.count-1))] }
    var body:some View {
        GeometryReader { g in
            let w=g.size.width
            let h=g.size.height
            ZStack {
                LinearGradient(colors:[tones[0],tones[1],tones[0]],startPoint:.topLeading,endPoint:.bottomTrailing)
                Ellipse()
                    .fill(LinearGradient(colors:[tones[1].opacity(0.85),tones[0],.black.opacity(0.6)],startPoint:.topLeading,endPoint:.bottomTrailing))
                    .frame(width:w*1.65,height:h*0.83)
                    .rotationEffect(.degrees(-33))
                    .offset(x:-w*0.36,y:-h*0.18)
                    .overlay {
                        Ellipse().strokeBorder(LinearGradient(colors:[.white.opacity(0.35),.clear,.white.opacity(0.08)],startPoint:.topLeading,endPoint:.bottomTrailing),lineWidth:max(1,w*0.008))
                            .frame(width:w*1.65,height:h*0.83).rotationEffect(.degrees(-33)).offset(x:-w*0.36,y:-h*0.18)
                    }
                Ellipse()
                    .fill(LinearGradient(colors:[tones[0],tones[1].opacity(0.9),tones[0]],startPoint:.topLeading,endPoint:.bottomTrailing))
                    .frame(width:w*1.5,height:h*0.65)
                    .rotationEffect(.degrees(32))
                    .offset(x:w*0.46,y:h*0.26)
                    .shadow(color:.black.opacity(0.35),radius:w*0.065,x:-w*0.04,y:-h*0.01)
                Ellipse()
                    .strokeBorder(LinearGradient(colors:[.white.opacity(0.33),.clear,.black.opacity(0.4)],startPoint:.topLeading,endPoint:.bottomTrailing),lineWidth:max(1,w*0.009))
                    .frame(width:w*1.5,height:h*0.65).rotationEffect(.degrees(32)).offset(x:w*0.46,y:h*0.26)
                RadialGradient(colors:[.white.opacity(0.1),.clear],center:.topTrailing,startRadius:0,endRadius:max(w,h)*0.7)
                LinearGradient(colors:[.black.opacity(0.11),.clear,.black.opacity(0.22)],startPoint:.top,endPoint:.bottom)
            }.frame(width:w,height:h).clipped()
        }.accessibilityHidden(true)
    }
}
struct StudioAppIcon:View {
    let name:String
    let symbol:String
    let custom:Bool
    let style:String?
    let android:Bool
    let rounded:Bool
    let accent:Color
    let size:CGFloat
    private var mono:Bool {style=="Моно"}
    private var radius:CGFloat { style=="Круг" || (android && style==nil) ? size/2 : rounded ? size*0.24 : size*0.12 }
    private var color:Color {
        switch name {
        case "Телефон","Сообщения":return Color(red:0.14,green:0.76,blue:0.32)
        case "Магазин":return Color(red:0.07,green:0.48,blue:0.96)
        case "Музыка":return Color(red:0.96,green:0.18,blue:0.35)
        case "Погода":return Color(red:0.14,green:0.55,blue:0.92)
        case "Часы","Калькулятор":return Color(white:0.12)
        case "Настройки","Камера":return Color(white:0.56)
        case "Галерея","Календарь","Заметки","Safari","Файлы","Контакты":return Color(white:0.96)
        default:return .indigo
        }
    }
    var body:some View {
        ZStack {
            RoundedRectangle(cornerRadius:radius).fill(mono ? AnyShapeStyle(accent.opacity(0.19)) : AnyShapeStyle(LinearGradient(colors:[color,color.opacity(0.82)],startPoint:.top,endPoint:.bottom)))
            if custom || mono || android {
                Image(systemName:symbol).font(.system(size:size*0.47,weight:.semibold)).foregroundStyle(mono ? accent : (color == Color(white:0.96) ? Color.blue : .white))
            } else {
                artwork
            }
        }.frame(width:size,height:size).clipShape(RoundedRectangle(cornerRadius:radius))
            .overlay(RoundedRectangle(cornerRadius:radius).strokeBorder(.white.opacity(0.13),lineWidth:0.6))
            .shadow(color:.black.opacity(0.2),radius:2,y:1)
    }
    @ViewBuilder private var artwork:some View {
        switch name {
        case "Галерея":
            ZStack {
                ForEach(0..<8) { i in
                    Capsule().fill([Color.red,.orange,.yellow,.green,.cyan,.blue,.purple,.pink][i].opacity(0.84)).frame(width:size*0.21,height:size*0.42).offset(y:-size*0.14).rotationEffect(.degrees(Double(i)*45))
                }
            }
        case "Календарь":
            VStack(spacing:0) {
                Text(Date().formatted(.dateTime.weekday(.abbreviated).locale(Locale(identifier:"ru_RU")))).font(.system(size:size*0.16,weight:.semibold)).foregroundStyle(.red)
                Text(Date().formatted(.dateTime.day())).font(.system(size:size*0.49,weight:.light)).foregroundStyle(.black)
            }
        case "Safari":
            ZStack {
                Circle().fill(LinearGradient(colors:[.cyan,.blue],startPoint:.top,endPoint:.bottom)).padding(size*0.10)
                ForEach(0..<12) { i in Capsule().fill(.white.opacity(0.8)).frame(width:max(0.6,size*0.018),height:size*0.055).offset(y:-size*0.32).rotationEffect(.degrees(Double(i)*30)) }
                Image(systemName:"location.north.fill").font(.system(size:size*0.47,weight:.regular)).foregroundStyle(.white).rotationEffect(.degrees(35))
                Image(systemName:"location.north.fill").font(.system(size:size*0.24,weight:.regular)).foregroundStyle(.red).rotationEffect(.degrees(35)).offset(x:size*0.05,y:-size*0.10)
            }
        case "Заметки":
            VStack(spacing:0) {
                Rectangle().fill(.yellow).frame(height:size*0.24)
                VStack(spacing:size*0.08) { ForEach(0..<4) { _ in Rectangle().fill(.gray.opacity(0.3)).frame(height:max(0.5,size*0.013)) } }.padding(size*0.1)
                Spacer(minLength:0)
            }
        case "Калькулятор":
            VStack(spacing:size*0.045) {
                RoundedRectangle(cornerRadius:2).fill(.white.opacity(0.55)).frame(height:size*0.12)
                LazyVGrid(columns:Array(repeating:GridItem(.flexible(),spacing:size*0.04),count:3),spacing:size*0.04) {
                    ForEach(0..<9) { i in Circle().fill(i%3==2 ? Color.orange : Color.gray).frame(height:size*0.12) }
                }
            }.padding(size*0.19)
        case "Магазин":
            ZStack {
                Capsule().fill(.white).frame(width:size*0.075,height:size*0.46).rotationEffect(.degrees(29))
                Capsule().fill(.white).frame(width:size*0.075,height:size*0.46).rotationEffect(.degrees(-29))
                Capsule().fill(.white).frame(width:size*0.51,height:size*0.07).offset(y:size*0.10)
            }
        case "Часы":
            ZStack {
                Circle().fill(.white).padding(size*0.085)
                ForEach(0..<12) { i in Capsule().fill(.black.opacity(0.75)).frame(width:max(0.6,size*0.017),height:size*0.048).offset(y:-size*0.32).rotationEffect(.degrees(Double(i)*30)) }
                Capsule().fill(.black).frame(width:size*0.035,height:size*0.22).offset(y:-size*0.08).rotationEffect(.degrees(-50))
                Capsule().fill(.black).frame(width:size*0.025,height:size*0.30).offset(y:-size*0.11).rotationEffect(.degrees(60))
                Circle().fill(.orange).frame(width:size*0.045,height:size*0.045)
            }
        case "Файлы": Image(systemName:"folder.fill").font(.system(size:size*0.50)).foregroundStyle(.blue)
        case "Камера": Image(systemName:"camera.fill").font(.system(size:size*0.48)).foregroundStyle(.black.opacity(0.8))
        case "Контакты": Image(systemName:"person.crop.circle.fill").font(.system(size:size*0.55)).foregroundStyle(.gray)
        case "Погода": Image(systemName:"cloud.sun.fill").font(.system(size:size*0.52)).symbolRenderingMode(.multicolor)
        default: Image(systemName:symbol).font(.system(size:size*0.49,weight:.medium)).foregroundStyle(.white)
        }
    }
}
