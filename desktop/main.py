import tkinter as tk
from tkinter import ttk, colorchooser
import json
from pathlib import Path
p=Path.home()/'.kikwox-studio.json'
defaults=dict(name='My Phone',os='Kikwox OS',ram='8',storage='128',battery='5000',accent='#456bd9',template='Custom')
try: data={**defaults,**json.loads(p.read_text())}
except Exception: data=defaults.copy()
root=tk.Tk()
root.title('Kikwox Phone Studio')
root.geometry('1000x700')
root.configure(bg='#17191f')
style=ttk.Style();style.theme_use('clam')
style.configure('TFrame',background='#17191f')
style.configure('TLabel',background='#17191f',foreground='white',font=('Segoe UI',11))
left=ttk.Frame(root,padding=24);left.pack(side='left',fill='y')
ttk.Label(left,text='DEVICE STUDIO',font=('Segoe UI',24,'bold')).pack(anchor='w',pady=16)
v={}
for key,label in [('template','Template'),('name','Device name'),('os','Operating system'),('ram','RAM (GB)'),('storage','Storage (GB)'),('battery','Battery (mAh)')]:
 ttk.Label(left,text=label).pack(anchor='w',pady=(12,3))
 v[key]=tk.StringVar(value=data[key])
 if key=='template':
  w=ttk.Combobox(left,textvariable=v[key],values=['Custom','iPhone 13','iPhone 14','iPhone 15','iPhone 16','Galaxy S24','Galaxy S25','Pixel 9'],state='readonly')
 else: w=ttk.Entry(left,textvariable=v[key])
 w.pack(fill='x')
canvas=tk.Canvas(root,bg='#22252d',highlightthickness=0);canvas.pack(side='right',fill='both',expand=True,padx=20,pady=20)
def draw(*args):
 canvas.delete('all')
 x=canvas.winfo_width()/2;y=canvas.winfo_height()/2
 canvas.create_rectangle(x-130,y-260,x+130,y+260,fill='#08090b',outline='#777',width=4)
 canvas.create_rectangle(x-120,y-248,x+120,y+248,fill=data['accent'],outline='')
 canvas.create_text(x,y-200,text=v['os'].get(),fill='white',font=('Segoe UI',20,'bold'))
 for i,name in enumerate(['Notes','Clock','Calculator','Settings','Store','Files']):
  a=x-78+(i%3)*78;b=y-90+(i//3)*90
  canvas.create_rectangle(a-25,b-25,a+25,b+25,fill='#eeeeee',outline='')
  canvas.create_text(a,b+38,text=name,fill='white')
 canvas.create_text(x,y+210,text=v['name'].get(),fill='white',font=('Segoe UI',14))
def color():
 c=colorchooser.askcolor(data['accent'])[1]
 if c: data['accent']=c;draw()
def save():
 data.update({k:s.get() for k,s in v.items()})
 p.write_text(json.dumps(data,ensure_ascii=False),encoding='utf-8')
 status.config(text='Saved locally')
ttk.Button(left,text='Wallpaper color',command=color).pack(fill='x',pady=12)
ttk.Button(left,text='Save project',command=save).pack(fill='x')
status=ttk.Label(left,text='');status.pack()
for s in v.values():s.trace_add('write',draw)
canvas.bind('<Configure>',draw)
root.mainloop()
