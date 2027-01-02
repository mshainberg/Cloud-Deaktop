#!/usr/bin/env python3
import re, subprocess, tkinter as tk
from tkinter import ttk, messagebox

BLUE="#0000ff"
FEATURED = [
    ("gimp","Image editor"), ("inkscape","Vector graphics editor"),
    ("audacity","Audio editor"), ("filezilla","FTP client"),
    ("gparted","Partition editor"), ("keepassxc","Password manager"),
    ("obs-studio","Screen recording and streaming"), ("kdenlive","Video editor"),
    ("geany","Code editor"), ("mousepad","Text editor"),
    ("transmission-gtk","BitTorrent client"), ("shotwell","Photo manager"),
    ("remmina","Remote desktop client"), ("qalculate-gtk","Calculator"),
    ("handbrake","Video transcoder"), ("krita","Digital painting")
]
def run(args):
    try:
        return subprocess.run(args, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=25)
    except Exception as e:
        class Result: returncode=1; stdout=str(e)
        return Result()
def installed(name):
    p=run(["dpkg-query","-W","-f=${Status}",name])
    return p.returncode == 0 and "install ok installed" in p.stdout

class Software(tk.Tk):
    def __init__(self):
        super().__init__()
        self.title("Matthew Linux Cloud — Software")
        self.geometry("880x600")
        self.minsize(680,440)
        self.configure(bg="white")
        self.items=[]
        head=tk.Frame(self,bg=BLUE,height=64); head.pack(fill="x")
        tk.Label(head,text="Software",bg=BLUE,fg="white",font=("Arial",20,"bold")).pack(side="left",padx=20,pady=14)
        tk.Label(head,text="Ubuntu APT catalogue",bg=BLUE,fg="white",font=("Arial",10)).pack(side="right",padx=20)
        bar=tk.Frame(self,bg="white"); bar.pack(fill="x",padx=18,pady=14)
        self.query=tk.StringVar()
        ent=ttk.Entry(bar,textvariable=self.query,font=("Arial",12)); ent.pack(side="left",fill="x",expand=True,ipady=7)
        ent.bind("<Return>",lambda e:self.search())
        ttk.Button(bar,text="Search",command=self.search).pack(side="left",padx=8)
        ttk.Button(bar,text="Refresh package lists",command=self.refresh).pack(side="left")
        body=tk.PanedWindow(self,bg="#dddddd",sashwidth=5); body.pack(fill="both",expand=True,padx=18,pady=(0,14))
        left=tk.Frame(body,bg="white"); right=tk.Frame(body,bg="white")
        body.add(left,width=390); body.add(right)
        self.list=tk.Listbox(left,font=("Arial",10),activestyle="dotbox",borderwidth=0,highlightthickness=0)
        self.list.pack(fill="both",expand=True,padx=8,pady=8); self.list.bind("<<ListboxSelect>>",self.select)
        self.name=tk.Label(right,text="Featured applications",bg="white",fg="#111111",font=("Arial",15,"bold"),wraplength=380,justify="left")
        self.name.pack(anchor="w",padx=16,pady=(18,8))
        self.status=tk.Label(right,text="Choose an application to see details.",bg="white",fg="#555555",font=("Arial",10),wraplength=390,justify="left")
        self.status.pack(anchor="w",padx=16)
        self.desc=tk.Text(right,wrap="word",height=12,bg="#f7f8fc",fg="#222222",relief="flat",font=("Arial",10),padx=10,pady=10)
        self.desc.pack(fill="both",expand=True,padx=16,pady=12)
        self.install=ttk.Button(right,text="Install application",command=self.install_selected,state="disabled")
        self.install.pack(anchor="w",padx=16,pady=(0,16))
        tk.Label(self,text="Packages are provided by Ubuntu's configured APT repositories. Some packages are command-line tools and won't have a desktop icon.",bg="white",fg="#666666",font=("Arial",9),wraplength=820).pack(fill="x",padx=18,pady=(0,10))
        self.load_featured()
        ent.focus_set()
    def show_items(self, items):
        self.items=items
        self.list.delete(0,"end")
        for pkg,summary in items:
            mark="✓ " if installed(pkg) else "  "
            self.list.insert("end",f"{mark}{pkg} — {summary[:58]}")
        if not items:
            self.name.config(text="No packages found")
            self.status.config(text="The local APT package index may be missing. Click ‘Refresh package lists’, wait for it to finish, then search again.")
            self.desc.delete("1.0","end")
            self.install.config(state="disabled")
    def load_featured(self):
        items=[]
        for pkg,summary in FEATURED:
            p=run(["apt-cache","show",pkg])
            if p.returncode == 0 and p.stdout.strip():
                items.append((pkg,summary))
        self.show_items(items)
        if items:
            self.name.config(text="Featured applications")
            self.status.config(text=f"{len(items)} applications available in the current Ubuntu package index.")
            self.desc.delete("1.0","end")
            self.desc.insert("1.0","Select an application to view its package description and installation status.")
    def search(self):
        q=self.query.get().strip()
        if not q:
            self.load_featured()
            return
        p=run(["apt-cache","search",q])
        items=[]
        for line in p.stdout.splitlines():
            if " - " not in line: continue
            pkg,summary=line.split(" - ",1)
            if re.fullmatch(r"[a-z0-9][a-z0-9+.-]*",pkg):
                items.append((pkg,summary))
        self.show_items(items[:200])
        if items:
            self.name.config(text=f"Search results for: {q}")
            self.status.config(text=f"Showing {min(len(items),200)} of {len(items)} matching packages.")
            self.desc.delete("1.0","end")
            self.desc.insert("1.0","Select a package to see its description and installation status.")
    def refresh(self):
        subprocess.Popen(["xfce4-terminal","--hold","--command",
            "bash -lc 'sudo apt-get update; echo; echo Package lists refreshed. Press Enter to close; read _'"])
        self.status.config(text="Package-list refresh opened in a terminal. Wait for it to finish, then click Search again.")
    def select(self,event=None):
        sel=self.list.curselection()
        if not sel:return
        pkg,summary=self.items[sel[0]]
        p=run(["apt-cache","show",pkg])
        desc=""
        for line in p.stdout.splitlines():
            if line.startswith("Description-en:"):
                desc=line.split(":",1)[1].strip(); break
        self.current=pkg
        yes=installed(pkg)
        self.name.config(text=pkg)
        self.status.config(text=("Installed" if yes else "Available to install")+" · "+summary)
        self.desc.delete("1.0","end")
        self.desc.insert("1.0",desc or summary)
        self.install.config(text="Installed" if yes else "Install application",state="disabled" if yes else "normal")
    def install_selected(self):
        pkg=getattr(self,"current",None)
        if not pkg or not re.fullmatch(r"[a-z0-9][a-z0-9+.-]*",pkg):return
        if not messagebox.askyesno("Install application",f"Install {pkg} and its required dependencies using Ubuntu APT?"):
            return
        script="/opt/matthew/scripts/install-apt-app.sh"
        subprocess.Popen(["xfce4-terminal","--hold","--command",f"bash -lc '{script} {pkg}'"])
        self.status.config(text="Installer opened in a terminal. Follow its progress there.")
Software().mainloop()
