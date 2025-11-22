import tkinter as tk
from tkinter import ttk, messagebox

COL_WIDTH = 140


class Table(ttk.Treeview):
    def __init__(self, master, columns, **kw):
        super().__init__(master, columns=columns, show="headings", **kw)

        for c in columns:
            self.heading(c, text=c)
            self.column(c, width=COL_WIDTH, anchor=tk.W)

        vsb = ttk.Scrollbar(master, orient="vertical", command=self.yview)
        self.configure(yscroll=vsb.set)

        self.grid(row=1, column=0, sticky="nsew")
        vsb.grid(row=1, column=1, sticky="ns")

        master.grid_rowconfigure(1, weight=1)
        master.grid_columnconfigure(0, weight=1)

    def load(self, rows):
        self.delete(*self.get_children())
        for r in rows:
            vals = list(r.values()) if isinstance(r, dict) else r
            self.insert("", tk.END, values=vals)


class LabeledEntry(ttk.Frame):
    def __init__(self, master, label, **kw):
        super().__init__(master)

        ttk.Label(self, text=label).grid(row=0, column=0, sticky="w")

        self.var = tk.StringVar()
        ttk.Entry(self, textvariable=self.var, **kw).grid(row=1, column=0, sticky="ew")

        self.grid_columnconfigure(0, weight=1)

    def get(self):
        v = self.var.get().strip()
        return v if v != "" else None

    def set(self, v):
        self.var.set("" if v is None else str(v))
