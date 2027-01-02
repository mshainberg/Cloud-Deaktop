#!/usr/bin/env python3
import re, subprocess, tkinter as tk
from tkinter import ttk, messagebox

BLUE="#0000ff"
def run(args):
    return subprocess.run(args, text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
def installed(name):
    p=run(["dpkg-query","-W","-f=${Status}","--",name])
    return p.returncode == 0 and "install ok installed" in p.stdout

class Software(tk.Tk):
    def __init__(self):
        super().__init__()
        self.title("Matthew Linux Cloud — Software")
        self.geometry("850x570")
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
        body=tk.PanedWindow(self,bg="#dddddd",sashwidth=5); body.pack(fill="both",expand=True,padx=18,pady=(0,14))
        left=tk.Frame(body,bg="white"); right=tk.Frame(body,bg="white")
        body.add(left,width=360); body.add(right)
        self.list=tk.Listbox(left,font=("Arial",10),activestyle="dotbox",borderwidth=0,highlightthickness=0)
        self.list.pack(fill="both",expand=True,padx=8,pady=8); self.list.bind("<<ListboxSelect>>",self.select)
        self.name=tk.Label(right,text="Search for an application",bg="white",fg="#111111",font=("Arial",15,"bold"),wraplength=380,justify="left")
        self.name.pack(anchor="w",padx=16,pady=(18,8))
        self.status=tk.Label(right,text="Choose a package to see details.",bg="white",fg="#555555",font=("Arial",10))
        self.status.pack(anchor="w",padx=16)
        self.desc=tk.Text(right,wrap="word",height=12,bg="#f7f8fc",fg="#222222",relief="flat",font=("Arial",10),padx=10,pady=10)
        self.desc.pack(fill="both",expand=True,padx=16,pady=12)
        self.install=ttk.Button(right,text="Install application",command=self.install_selected,state="disabled")
        self.install.pack(anchor="w",padx=16,pady=(0,16))
        tk.Label(self,text="Applications come from Ubuntu's configured APT repositories. Some packages are command-line tools and won't have a desktop icon.",bg="white",fg="#666666",font=("Arial",9),wraplength=800).pack(fill="x",padx=18,pady=(0,10))
        ent.focus_set()
    def search(self):
        q=self.query.get().strip()
        if not q:
            return
        self.list.delete(0,"end"); self.items=[]
        p=run(["apt-cache","search",q])
        for line in p.stdout.splitlines():
            if " - " not in line: continue
            pkg,summary=line.split(" - ",1)
            if not re.fullmatch(r"[a-z0-9][a-z0-9+.-]*",pkg): continue
            self.items.append((pkg,summary))
        for pkg,summary in self.items[:150]:
            mark="✓ " if installed(pkg) else "  "
            self.list.insert("end",f"{mark}{pkg} — {summary[:58]}")
        if not self.items:
            self.name.config(text="No matching packages")
            self.status.config(text="Try a shorter search term.")
            self.desc.delete("1.0","end")
            self.install.config(state="disabled")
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
        subprocess.Popen(["xfce4-terminal","--hold","--command",f"bash -lc 'sudo {script} {pkg}'"])
        self.status.config(text="Installer opened in a terminal. Follow its progress there.")
Software().mainloop()
