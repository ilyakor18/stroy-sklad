"""
Клиентское приложение для учета строительных материалов
"""
import tkinter as tk
from ui import WarehouseApp

def main():
    root = tk.Tk()
    app = WarehouseApp(root)
    root.mainloop()

if __name__ == "__main__":
    main()
