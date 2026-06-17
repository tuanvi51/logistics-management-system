# ==============================================================================
# FILE: gui_app.py
# MỤC ĐÍCH: Ứng dụng Desktop quản lý Cơ sở dữ liệu Logistics và kết nối hệ thống
# CÁCH CHẠY: python gui_app.py
# ==============================================================================

import tkinter as tk
from tkinter import ttk, messagebox
import psycopg2
from psycopg2 import extras

# Cấu hình màu sắc giao diện (Modern Dark Mode)
BG_MAIN = "#1e1e24"      # Nền chính tối
BG_CARD = "#2b2b36"      # Nền thẻ nhập liệu/bảng
FG_TEXT = "#f0f0f5"      # Chữ trắng sáng
ACCENT_BLUE = "#00adb5"  # Xanh Neon làm điểm nhấn
ACCENT_RED = "#ff2e63"   # Đỏ Neon cảnh báo sự cố
ACCENT_GREEN = "#23c58f" # Xanh lục thành công

class LogisticsGUI:
    def __init__(self, root):
        self.root = root
        self.root.title("Logistics Database Management - Admin Dashboard")
        self.root.geometry("900x650")
        self.root.configure(bg=BG_MAIN)
        
        self.conn = None
        self.style = ttk.Style()
        self.setup_styles()
        
        # Tiêu đề ứng dụng
        title_label = tk.Label(
            self.root, 
            text="LOGISTICS DATABASE CONTROL CENTER", 
            font=("Segoe UI", 16, "bold"), 
            bg=BG_MAIN, 
            fg=ACCENT_BLUE
        )
        title_label.pack(pady=10)

        # 1. BẢNG KẾT NỐI DATABASE
        self.conn_frame = tk.LabelFrame(
            self.root, 
            text=" Database Connection Settings ", 
            font=("Segoe UI", 10, "bold"), 
            bg=BG_MAIN, 
            fg=FG_TEXT,
            bd=2,
            padx=10,
            pady=10
        )
        self.conn_frame.pack(fill="x", padx=15, pady=5)
        self.build_connection_form()

        # 2. KHU VỰC CHỨC NĂNG (TABS) - CHỈ HIỂN THỊ KHI ĐÃ KẾT NỐI
        self.notebook = ttk.Notebook(self.root, style="Custom.TNotebook")
        self.notebook.pack(fill="both", expand=True, padx=15, pady=10)
        
        self.tab_tracking = tk.Frame(self.notebook, bg=BG_MAIN)
        self.tab_invoices = tk.Frame(self.notebook, bg=BG_MAIN)
        self.tab_drivers = tk.Frame(self.notebook, bg=BG_MAIN)
        
        self.notebook.add(self.tab_tracking, text="  Package Tracking  ")
        self.notebook.add(self.tab_invoices, text="  Invoices & Finance  ")
        self.notebook.add(self.tab_drivers, text="  Drivers Workload  ")
        
        self.build_tab_tracking()
        self.build_tab_invoices()
        self.build_tab_drivers()
        
        # Khóa các tính năng khi chưa kết nối
        self.toggle_tabs_state("disabled")

    def setup_styles(self):
        # Cấu hình giao diện ttk để đồng bộ với dark mode
        self.style.theme_use("clam")
        self.style.configure("Custom.TNotebook", background=BG_MAIN, borderwidth=0)
        self.style.configure("Custom.TNotebook.Tab", background=BG_CARD, foreground=FG_TEXT, font=("Segoe UI", 10, "bold"), padding=[12, 5])
        self.style.map("Custom.TNotebook.Tab", background=[("selected", ACCENT_BLUE)], foreground=[("selected", BG_MAIN)])
        
        self.style.configure("Treeview", background=BG_CARD, fieldbackground=BG_CARD, foreground=FG_TEXT, rowheight=25, font=("Segoe UI", 9))
        self.style.configure("Treeview.Heading", background=BG_MAIN, foreground=ACCENT_BLUE, font=("Segoe UI", 9, "bold"))
        self.style.map("Treeview", background=[("selected", ACCENT_BLUE)], foreground=[("selected", BG_MAIN)])

    def build_connection_form(self):
        # Dòng 1: Host & Port
        tk.Label(self.conn_frame, text="Host:", bg=BG_MAIN, fg=FG_TEXT).grid(row=0, column=0, sticky="w", pady=5)
        self.ent_host = tk.Entry(self.conn_frame, width=15, bg=BG_CARD, fg=FG_TEXT, bd=1)
        self.ent_host.insert(0, "localhost")
        self.ent_host.grid(row=0, column=1, padx=5)

        tk.Label(self.conn_frame, text="Port:", bg=BG_MAIN, fg=FG_TEXT).grid(row=0, column=2, sticky="w", pady=5)
        self.ent_port = tk.Entry(self.conn_frame, width=10, bg=BG_CARD, fg=FG_TEXT, bd=1)
        self.ent_port.insert(0, "5432")
        self.ent_port.grid(row=0, column=3, padx=5)

        tk.Label(self.conn_frame, text="Database:", bg=BG_MAIN, fg=FG_TEXT).grid(row=0, column=4, sticky="w", pady=5)
        self.ent_db = tk.Entry(self.conn_frame, width=15, bg=BG_CARD, fg=FG_TEXT, bd=1)
        self.ent_db.insert(0, "postgres")
        self.ent_db.grid(row=0, column=5, padx=5)

        # Dòng 2: User & Password & Nút kết nối
        tk.Label(self.conn_frame, text="User:", bg=BG_MAIN, fg=FG_TEXT).grid(row=1, column=0, sticky="w", pady=5)
        self.ent_user = tk.Entry(self.conn_frame, width=15, bg=BG_CARD, fg=FG_TEXT, bd=1)
        self.ent_user.insert(0, "mars")
        self.ent_user.grid(row=1, column=1, padx=5)

        tk.Label(self.conn_frame, text="Password:", bg=BG_MAIN, fg=FG_TEXT).grid(row=1, column=2, sticky="w", pady=5)
        self.ent_pwd = tk.Entry(self.conn_frame, width=10, show="*", bg=BG_CARD, fg=FG_TEXT, bd=1)
        self.ent_pwd.grid(row=1, column=3, padx=5)

        self.btn_connect = tk.Button(
            self.conn_frame, 
            text=" Connect DB ", 
            command=self.connect_database, 
            bg=ACCENT_BLUE, 
            fg=BG_MAIN, 
            font=("Segoe UI", 9, "bold"),
            activebackground=FG_TEXT
        )
        self.btn_connect.grid(row=1, column=4, columnspan=2, padx=5, sticky="ew")

    def connect_database(self):
        try:
            self.conn = psycopg2.connect(
                host=self.ent_host.get(),
                port=self.ent_port.get(),
                dbname=self.ent_db.get(),
                user=self.ent_user.get(),
                password=self.ent_pwd.get()
            )
            messagebox.showinfo("Success", "Kết nối Database thành công!")
            self.btn_connect.config(text=" Connected ", bg=ACCENT_GREEN, state="disabled")
            self.toggle_tabs_state("normal")
            
            # Tải dữ liệu ban đầu cho các tab
            self.notebook.select(0)
            self.search_tracking()
            self.load_invoices_data()
            self.load_drivers_data()
        except Exception as e:
            messagebox.showerror("Connection Error", f"Lỗi kết nối: {e}")

    def toggle_tabs_state(self, state):
        for tab_id in self.notebook.tabs():
            self.notebook.tab(tab_id, state=state)

    # ==========================================
    # TAB 1: PACKAGE TRACKING TIMELINE
    # ==========================================
    def build_tab_tracking(self):
        search_frame = tk.Frame(self.tab_tracking, bg=BG_MAIN)
        search_frame.pack(fill="x", pady=10)
        
        tk.Label(search_frame, text="Enter Tracking Number:", bg=BG_MAIN, fg=FG_TEXT, font=("Segoe UI", 10)).pack(side="left", padx=10)
        self.ent_track = tk.Entry(search_frame, bg=BG_CARD, fg=FG_TEXT, font=("Segoe UI", 10), width=25, bd=1)
        self.ent_track.insert(0, "VĐ-HN-HCMC-001")
        self.ent_track.pack(side="left", padx=5)
        
        tk.Button(
            search_frame, 
            text=" Search Journey ", 
            command=self.search_tracking, 
            bg=ACCENT_BLUE, 
            fg=BG_MAIN, 
            font=("Segoe UI", 9, "bold")
        ).pack(side="left", padx=10)

        # Khu vực thông tin đơn hàng
        self.info_label = tk.Label(self.tab_tracking, text="Package Details: Please search a tracking number", bg=BG_MAIN, fg=FG_TEXT, font=("Segoe UI", 10, "italic"))
        self.info_label.pack(pady=5, anchor="w", padx=15)

        # Bảng hiển thị lịch sử hành trình
        self.tree_track = ttk.Treeview(
            self.tab_tracking, 
            columns=("time", "status", "location", "note"), 
            show="headings"
        )
        self.tree_track.heading("time", text="Event Time")
        self.tree_track.heading("status", text="Status")
        self.tree_track.heading("location", text="Location Context")
        self.tree_track.heading("note", text="Courier Notes")
        
        self.tree_track.column("time", width=150, anchor="center")
        self.tree_track.column("status", width=120, anchor="center")
        self.tree_track.column("location", width=200, anchor="w")
        self.tree_track.column("note", width=300, anchor="w")
        self.tree_track.pack(fill="both", expand=True, padx=15, pady=5)
        
        # Định cấu hình tags màu sắc cho trạng thái sự kiện
        self.tree_track.tag_configure('incident', foreground=ACCENT_RED)
        self.tree_track.tag_configure('return', foreground="#ffaa00")
        self.tree_track.tag_configure('delivered', foreground=ACCENT_GREEN)

    def search_tracking(self):
        if not self.conn:
            return
        
        track_num = self.ent_track.get().strip()
        cursor = self.conn.cursor(cursor_factory=extras.DictCursor)
        
        # 1. Tìm thông tin tổng quan đơn hàng
        cursor.execute("SELECT ma_van_don, trang_thai, trong_luong_kg, dia_chi_nhan FROM van_don WHERE ma_theo_doi = %s", (track_num,))
        van_don = cursor.fetchone()
        
        if not van_don:
            messagebox.showwarning("Not Found", "Mã vận đơn không tồn tại!")
            return
            
        self.info_label.config(
            text=f"ID: {track_num}  |  Trạng thái: {van_don['trang_thai'].upper()}  |  Trọng lượng: {van_don['trong_luong_kg']} kg  |  Đến: {van_don['dia_chi_nhan']}",
            font=("Segoe UI", 10, "bold"),
            fg=ACCENT_GREEN
        )
        
        # 2. Lấy danh sách timeline hành trình từ CSDL
        cursor.execute("""
            SELECT thoi_gian_su_kien, trang_thai, mo_ta_vi_tri, ghi_chu 
            FROM su_kien_theo_doi 
            WHERE ma_van_don = %s 
            ORDER BY thoi_gian_su_kien ASC
        """, (van_don['ma_van_don'],))
        
        # Clear bảng cũ
        for item in self.tree_track.get_children():
            self.tree_track.delete(item)
            
        # Nạp dữ liệu mới
        for row in cursor.fetchall():
            status_val = row['trang_thai'].lower()
            tag_name = ""
            if status_val == 'that_lac':
                tag_name = 'incident'
            elif status_val == 'hoan_hang':
                tag_name = 'return'
            elif status_val == 'da_giao':
                tag_name = 'delivered'
                
            self.tree_track.insert("", "end", values=(
                row['thoi_gian_su_kien'].strftime("%Y-%m-%d %H:%M:%S"),
                row['trang_thai'].upper(),
                row['mo_ta_vi_tri'],
                row['ghi_chu']
            ), tags=(tag_name,) if tag_name else ())
        cursor.close()

    # ==========================================
    # TAB 2: INVOICES & FINANCE REPORT
    # ==========================================
    def build_tab_invoices(self):
        # Bảng hiển thị danh sách hóa đơn
        self.tree_inv = ttk.Treeview(
            self.tab_invoices, 
            columns=("id", "customer", "subtotal", "tax", "total", "status", "deadline"), 
            show="headings"
        )
        self.tree_inv.heading("id", text="Tracking ID")
        self.tree_inv.heading("customer", text="Customer Name")
        self.tree_inv.heading("subtotal", text="Subtotal (đ)")
        self.tree_inv.heading("tax", text="VAT Tax (đ)")
        self.tree_inv.heading("total", text="Total (đ)")
        self.tree_inv.heading("status", text="Payment Status")
        self.tree_inv.heading("deadline", text="Deadline")
        
        self.tree_inv.column("id", width=120, anchor="center")
        self.tree_inv.column("customer", width=150, anchor="w")
        self.tree_inv.column("subtotal", width=100, anchor="e")
        self.tree_inv.column("tax", width=80, anchor="e")
        self.tree_inv.column("total", width=110, anchor="e")
        self.tree_inv.column("status", width=120, anchor="center")
        self.tree_inv.column("deadline", width=100, anchor="center")
        self.tree_inv.pack(fill="both", expand=True, padx=15, pady=15)
        
        # Định cấu hình tags màu sắc cho hóa đơn
        self.tree_inv.tag_configure('unpaid', foreground="#ffaa00")
        self.tree_inv.tag_configure('paid', foreground=ACCENT_GREEN)
        self.tree_inv.tag_configure('overdue', foreground=ACCENT_RED)

    def load_invoices_data(self):
        if not self.conn:
            return
        
        cursor = self.conn.cursor(cursor_factory=extras.DictCursor)
        cursor.execute("""
            SELECT v.ma_theo_doi, k.ho_ten, h.tong_truoc_thue, h.thue, h.tong_tien, h.trang_thai, h.han_thanh_toan
            FROM hoa_don h
            JOIN van_don v ON h.ma_van_don = v.ma_van_don
            JOIN khach_hang k ON h.ma_khach_hang = k.ma_khach_hang
            ORDER BY h.ngay_tao DESC
            LIMIT 50
        """)
        
        for item in self.tree_inv.get_children():
            self.tree_inv.delete(item)
            
        for row in cursor.fetchall():
            status_val = row['trang_thai'].lower()
            tag_name = ""
            if status_val == 'da_thanh_toan':
                tag_name = 'paid'
            elif status_val == 'chua_thanh_toan':
                tag_name = 'unpaid'
            elif status_val == 'qua_han':
                tag_name = 'overdue'
                
            self.tree_inv.insert("", "end", values=(
                row['ma_theo_doi'],
                row['ho_ten'],
                f"{row['tong_truoc_thue']:,.0f}",
                f"{row['thue']:,.0f}",
                f"{row['tong_tien']:,.0f}",
                row['trang_thai'].upper(),
                row['han_thanh_toan'].strftime("%Y-%m-%d")
            ), tags=(tag_name,) if tag_name else ())
        cursor.close()

    # ==========================================
    # TAB 3: DRIVER PERFORMANCE
    # ==========================================
    def build_tab_drivers(self):
        self.tree_drv = ttk.Treeview(
            self.tab_drivers, 
            columns=("name", "license", "vehicle", "completed", "running", "hours"), 
            show="headings"
        )
        self.tree_drv.heading("name", text="Driver Name")
        self.tree_drv.heading("license", text="License No")
        self.tree_drv.heading("vehicle", text="Assigned Vehicle")
        self.tree_drv.heading("completed", text="Completed Legs")
        self.tree_drv.heading("running", text="In-Transit Legs")
        self.tree_drv.heading("hours", text="Total Driving (Hours)")
        
        self.tree_drv.column("name", width=150, anchor="w")
        self.tree_drv.column("license", width=120, anchor="center")
        self.tree_drv.column("vehicle", width=120, anchor="center")
        self.tree_drv.column("completed", width=120, anchor="center")
        self.tree_drv.column("running", width=120, anchor="center")
        self.tree_drv.column("hours", width=150, anchor="e")
        self.tree_drv.pack(fill="both", expand=True, padx=15, pady=15)
        
        # Định cấu hình tags màu sắc cho tài xế
        self.tree_drv.tag_configure('active', foreground=ACCENT_BLUE)

    def load_drivers_data(self):
        if not self.conn:
            return
        
        cursor = self.conn.cursor(cursor_factory=extras.DictCursor)
        cursor.execute("""
            SELECT 
                t.ho_ten as ten_tai_xe,
                t.bang_lai,
                p.bien_so as xe_mac_dinh,
                COUNT(CASE WHEN c.trang_thai = 'hoan_thanh' THEN 1 END) as so_chuyen_da_xong,
                COUNT(CASE WHEN c.trang_thai = 'dang_di_chuyen' THEN 1 END) as so_chuyen_dang_chay,
                ROUND(SUM(COALESCE(EXTRACT(EPOCH FROM (c.thoi_gian_den - c.thoi_gian_khoi_hanh)) / 3600, 0))::numeric, 1) as tong_so_gio_lai_thuc_te
            FROM tai_xe t
            LEFT JOIN phuong_tien p ON t.ma_phuong_tien = p.ma_phuong_tien
            LEFT JOIN chang_van_chuyen c ON t.ma_tai_xe = c.ma_tai_xe
            GROUP BY t.ma_tai_xe, t.ho_ten, t.bang_lai, p.bien_so
            ORDER BY so_chuyen_da_xong DESC
        """)
        
        for item in self.tree_drv.get_children():
            self.tree_drv.delete(item)
            
        for row in cursor.fetchall():
            tag_name = ""
            if row['so_chuyen_dang_chay'] > 0:
                tag_name = 'active'
                
            self.tree_drv.insert("", "end", values=(
                row['ten_tai_xe'],
                row['bang_lai'],
                row['xe_mac_dinh'] or "N/A",
                row['so_chuyen_da_xong'],
                row['so_chuyen_dang_chay'],
                f"{row['tong_so_gio_lai_thuc_te']:.1f}"
            ), tags=(tag_name,) if tag_name else ())
        cursor.close()

if __name__ == "__main__":
    root = tk.Tk()
    app = LogisticsGUI(root)
    root.mainloop()
