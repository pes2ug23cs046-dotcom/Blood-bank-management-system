import tkinter as tk
from tkinter import ttk, messagebox

from db import DB
from widgets import LabeledEntry, Table


# ----------------------------
# Donors CRUD TAB
# ----------------------------

def _tab_donors(self):
    f = ttk.Frame(self)

    # Form
    form = ttk.Frame(f)
    form.grid(row=0, column=0, sticky="ew", padx=8, pady=6)

    self.d_id = LabeledEntry(form, "Donor_Id")
    self.d_id.grid(row=0, column=0, padx=6)

    self.d_fn = LabeledEntry(form, "Fname")
    self.d_fn.grid(row=0, column=1, padx=6)

    self.d_ln = LabeledEntry(form, "Lname")
    self.d_ln.grid(row=0, column=2, padx=6)

    self.d_bg = LabeledEntry(form, "Blood_Group")
    self.d_bg.grid(row=0, column=3, padx=6)

    self.d_city = LabeledEntry(form, "City")
    self.d_city.grid(row=0, column=4, padx=6)

    # Buttons
    btns = ttk.Frame(f)
    btns.grid(row=0, column=1, sticky="w")

    ttk.Button(btns, text="Create", command=self.create_donor).grid(row=0, column=0, padx=4)
    ttk.Button(btns, text="Update", command=self.update_donor).grid(row=0, column=1, padx=4)
    ttk.Button(btns, text="Delete", command=self.delete_donor).grid(row=0, column=2, padx=4)
    ttk.Button(btns, text="Refresh", command=self.load_donors).grid(row=0, column=3, padx=4)

    # Table
    self.tbl_donors = Table(
        f,
        ["Donor_Id", "Fname", "Middle_name", "Lname", "Blood_Group",
         "Last_donation_date", "Street", "City", "Zipcode"]
    )
    self.load_donors()

    return f


def load_donors(self):
    rows = self.db.q("SELECT * FROM Donor ORDER BY Donor_Id")
    self.tbl_donors.load(rows)


def create_donor(self):
    try:
        self.db.x(
            "INSERT INTO Donor (Donor_Id, Fname, Lname, Blood_Group, City) "
            "VALUES (%s,%s,%s,%s,%s)",
            (
                int(self.d_id.get()),
                self.d_fn.get(),
                self.d_ln.get(),
                self.d_bg.get(),
                self.d_city.get()
            )
        )
        self.load_donors()
        messagebox.showinfo("OK", "Donor created")
    except Exception as e:
        messagebox.showerror("Error", str(e))


def update_donor(self):
    try:
        self.db.x(
            "UPDATE Donor SET Fname=%s, Lname=%s, Blood_Group=%s, City=%s "
            "WHERE Donor_Id=%s",
            (
                self.d_fn.get(),
                self.d_ln.get(),
                self.d_bg.get(),
                self.d_city.get(),
                int(self.d_id.get())
            )
        )
        self.load_donors()
        messagebox.showinfo("OK", "Updated")
    except Exception as e:
        messagebox.showerror("Error", str(e))


def delete_donor(self):
    try:
        self.db.x("DELETE FROM Donor WHERE Donor_Id=%s", (int(self.d_id.get()),))
        self.load_donors()
        messagebox.showinfo("OK", "Deleted")
    except Exception as e:
        messagebox.showerror("Error", str(e))


# ----------------------------
# Patients CRUD TAB
# ----------------------------

def _tab_patients(self):
    f = ttk.Frame(self)

    # Form
    form = ttk.Frame(f)
    form.grid(row=0, column=0, sticky="ew", padx=8, pady=6)

    self.p_id = LabeledEntry(form, "Patient_Id")
    self.p_id.grid(row=0, column=0, padx=6)

    self.p_fn = LabeledEntry(form, "Fname")
    self.p_fn.grid(row=0, column=1, padx=6)

    self.p_ln = LabeledEntry(form, "Lname")
    self.p_ln.grid(row=0, column=2, padx=6)

    self.p_bg = LabeledEntry(form, "Blood_Group")
    self.p_bg.grid(row=0, column=3, padx=6)

    # Buttons
    btns = ttk.Frame(f)
    btns.grid(row=0, column=1, sticky="w")

    ttk.Button(btns, text="Create", command=self.create_patient).grid(row=0, column=0, padx=4)
    ttk.Button(btns, text="Update", command=self.update_patient).grid(row=0, column=1, padx=4)
    ttk.Button(btns, text="Delete", command=self.delete_patient).grid(row=0, column=2, padx=4)
    ttk.Button(btns, text="Refresh", command=self.load_patients).grid(row=0, column=3, padx=4)

    # Table
    self.tbl_patients = Table(
        f,
        ["Patient_Id", "Disease", "Blood_Group", "Fname", "Middle_name",
         "Lname", "City", "request_id"]
    )
    self.load_patients()

    return f


def load_patients(self):
    rows = self.db.q(
        "SELECT Patient_Id, Disease, Blood_Group, Fname, Middle_name, "
        "Lname, City, request_id FROM Patient ORDER BY Patient_Id"
    )
    self.tbl_patients.load(rows)


def create_patient(self):
    try:
        self.db.x(
            "INSERT INTO Patient (Patient_Id, Fname, Lname, Blood_Group) "
            "VALUES (%s,%s,%s,%s)",
            (
                int(self.p_id.get()),
                self.p_fn.get(),
                self.p_ln.get(),
                self.p_bg.get()
            )
        )
        self.load_patients()
        messagebox.showinfo("OK", "Patient created")
    except Exception as e:
        messagebox.showerror("Error", str(e))
