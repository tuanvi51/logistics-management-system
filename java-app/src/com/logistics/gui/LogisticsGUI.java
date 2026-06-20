package com.logistics.gui;

import com.logistics.dao.DatabaseConnection;
import com.logistics.dao.DriverDAO;
import com.logistics.dao.InvoiceDAO;
import com.logistics.dao.TrackingDAO;
import com.logistics.model.DriverWorkload;
import com.logistics.model.Invoice;
import com.logistics.model.Shipment;
import com.logistics.model.TrackingEvent;
import java.awt.BorderLayout;
import java.awt.Dimension;
import java.awt.FlowLayout;
import java.awt.GridBagConstraints;
import java.awt.GridBagLayout;
import java.awt.Insets;
import java.awt.event.ActionEvent;
import java.awt.event.ActionListener;
import java.sql.SQLException;
import java.text.SimpleDateFormat;
import java.util.List;
import javax.swing.BorderFactory;
import javax.swing.JButton;
import javax.swing.JFrame;
import javax.swing.JLabel;
import javax.swing.JOptionPane;
import javax.swing.JPanel;
import javax.swing.JPasswordField;
import javax.swing.JScrollPane;
import javax.swing.JTabbedPane;
import javax.swing.JTable;
import javax.swing.JTextField;
import javax.swing.SwingConstants;
import javax.swing.SwingUtilities;
import javax.swing.border.TitledBorder;
import javax.swing.table.DefaultTableModel;
import javax.swing.table.JTableHeader;

public class LogisticsGUI extends JFrame {
    
    // Connection UI Elements
    private JTextField tfHost, tfPort, tfDb, tfUser;
    private JPasswordField pfPassword;
    private JButton btnConnect;
    private JPanel connPanel;

    // Tabs
    private JTabbedPane tabbedPane;
    private JPanel tabTracking, tabInvoices, tabDrivers;

    // Tracking UI Elements
    private JTextField tfTrackingNum;
    private JButton btnSearch;
    private JLabel lblPackageDetails;
    private JTable tblTracking;
    private DefaultTableModel modelTracking;

    // Invoices UI Elements
    private JTable tblInvoices;
    private DefaultTableModel modelInvoices;

    // Drivers UI Elements
    private JTable tblDrivers;
    private DefaultTableModel modelDrivers;

    // DAOs
    private final TrackingDAO trackingDAO = new TrackingDAO();
    private final InvoiceDAO invoiceDAO = new InvoiceDAO();
    private final DriverDAO driverDAO = new DriverDAO();

    // Date Formatters
    private final SimpleDateFormat dateTimeFormat = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
    private final SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd");

    public LogisticsGUI() {
        super("Logistics Database Management - Admin Dashboard");
        initUI();
    }

    private void initUI() {
        setSize(950, 700);
        setDefaultCloseOperation(JFrame.EXIT_ON_CLOSE);
        setLocationRelativeTo(null);
        getContentPane().setBackground(ModernTheme.BG_MAIN);
        setLayout(new BorderLayout(10, 10));

        // 1. App Title
        JLabel lblTitle = new JLabel("LOGISTICS DATABASE CONTROL CENTER", SwingConstants.CENTER);
        lblTitle.setFont(ModernTheme.FONT_TITLE);
        lblTitle.setForeground(ModernTheme.ACCENT_BLUE);
        lblTitle.setBorder(BorderFactory.createEmptyBorder(10, 0, 5, 0));
        add(lblTitle, BorderLayout.NORTH);

        // 2. Connection Form Panel
        buildConnectionPanel();

        // 3. Tabbed Pane
        tabbedPane = new JTabbedPane();
        tabbedPane.setBackground(ModernTheme.BG_MAIN);
        tabbedPane.setForeground(ModernTheme.FG_TEXT);
        tabbedPane.setFont(ModernTheme.FONT_HEADER);
        tabbedPane.setBorder(BorderFactory.createEmptyBorder(5, 10, 10, 10));

        // Build Tabs
        buildTabTracking();
        buildTabInvoices();
        buildTabDrivers();

        // Add tabs
        tabbedPane.addTab("  Package Tracking  ", tabTracking);
        tabbedPane.addTab("  Invoices & Finance  ", tabInvoices);
        tabbedPane.addTab("  Drivers Workload  ", tabDrivers);

        // Disable tabs initially
        toggleTabsState(false);

        // Layout Connection Panel and Tabs
        JPanel centerPanel = new JPanel(new BorderLayout(0, 5));
        centerPanel.setOpaque(false);
        centerPanel.add(connPanel, BorderLayout.NORTH);
        centerPanel.add(tabbedPane, BorderLayout.CENTER);
        add(centerPanel, BorderLayout.CENTER);
    }

    private void buildConnectionPanel() {
        connPanel = new JPanel(new GridBagLayout());
        connPanel.setBackground(ModernTheme.BG_MAIN);
        
        TitledBorder titledBorder = BorderFactory.createTitledBorder(
                BorderFactory.createLineBorder(new java.awt.Color(0xcc, 0xcc, 0xcc), 1),
                " Database Connection Settings ",
                TitledBorder.LEFT,
                TitledBorder.TOP,
                ModernTheme.FONT_HEADER,
                ModernTheme.FG_TEXT
        );
        connPanel.setBorder(BorderFactory.createCompoundBorder(
                BorderFactory.createEmptyBorder(5, 15, 5, 15),
                titledBorder
        ));

        GridBagConstraints gbc = new GridBagConstraints();
        gbc.insets = new Insets(5, 8, 5, 8);
        gbc.fill = GridBagConstraints.HORIZONTAL;

        // Row 0: Host, Port, Database
        gbc.gridy = 0;

        gbc.gridx = 0;
        JLabel lblHost = new JLabel("Host:");
        ModernTheme.styleComponent(lblHost);
        connPanel.add(lblHost, gbc);

        gbc.gridx = 1;
        tfHost = new JTextField("localhost", 10);
        ModernTheme.styleTextField(tfHost);
        connPanel.add(tfHost, gbc);

        gbc.gridx = 2;
        JLabel lblPort = new JLabel("Port:");
        ModernTheme.styleComponent(lblPort);
        connPanel.add(lblPort, gbc);

        gbc.gridx = 3;
        tfPort = new JTextField("5432", 6);
        ModernTheme.styleTextField(tfPort);
        connPanel.add(tfPort, gbc);

        gbc.gridx = 4;
        JLabel lblDb = new JLabel("Database:");
        ModernTheme.styleComponent(lblDb);
        connPanel.add(lblDb, gbc);

        gbc.gridx = 5;
        tfDb = new JTextField("postgres", 10);
        ModernTheme.styleTextField(tfDb);
        connPanel.add(tfDb, gbc);

        // Row 1: User, Password, Connect Button
        gbc.gridy = 1;

        gbc.gridx = 0;
        JLabel lblUser = new JLabel("User:");
        ModernTheme.styleComponent(lblUser);
        connPanel.add(lblUser, gbc);

        gbc.gridx = 1;
        tfUser = new JTextField("mars", 10);
        ModernTheme.styleTextField(tfUser);
        connPanel.add(tfUser, gbc);

        gbc.gridx = 2;
        JLabel lblPass = new JLabel("Password:");
        ModernTheme.styleComponent(lblPass);
        connPanel.add(lblPass, gbc);

        gbc.gridx = 3;
        pfPassword = new JPasswordField(10);
        pfPassword.setBackground(ModernTheme.BG_CARD);
        pfPassword.setForeground(ModernTheme.FG_TEXT);
        pfPassword.setCaretColor(ModernTheme.FG_TEXT);
        pfPassword.setBorder(BorderFactory.createLineBorder(new java.awt.Color(0xcc, 0xcc, 0xcc), 1));
        connPanel.add(pfPassword, gbc);

        gbc.gridx = 4;
        gbc.gridwidth = 2;
        btnConnect = new JButton(" Connect DB ");
        ModernTheme.styleButton(btnConnect, ModernTheme.ACCENT_BLUE, java.awt.Color.WHITE);
        connPanel.add(btnConnect, gbc);

        // Action Listener for Connect
        btnConnect.addActionListener(new ActionListener() {
            @Override
            public void actionPerformed(ActionEvent e) {
                connectToDatabase();
            }
        });
    }

    private void connectToDatabase() {
        String host = tfHost.getText().trim();
        String port = tfPort.getText().trim();
        String db = tfDb.getText().trim();
        String user = tfUser.getText().trim();
        String password = new String(pfPassword.getPassword());

        try {
            DatabaseConnection.getInstance().connect(host, port, db, user, password);
            JOptionPane.showMessageDialog(this, "Kết nối Database thành công!", "Success", JOptionPane.INFORMATION_MESSAGE);
            
            // UI state updates
            tfHost.setEnabled(false);
            tfPort.setEnabled(false);
            tfDb.setEnabled(false);
            tfUser.setEnabled(false);
            pfPassword.setEnabled(false);
            btnConnect.setText(" Connected ");
            btnConnect.setBackground(ModernTheme.ACCENT_GREEN);
            btnConnect.setForeground(java.awt.Color.WHITE);
            btnConnect.setEnabled(false);

            toggleTabsState(true);
            tabbedPane.setSelectedIndex(0);

            // Auto-load data
            searchTracking();
            loadInvoicesData();
            loadDriversData();

        } catch (SQLException ex) {
            JOptionPane.showMessageDialog(this, "Lỗi kết nối: " + ex.getMessage(), "Connection Error", JOptionPane.ERROR_MESSAGE);
        }
    }

    private void toggleTabsState(boolean enabled) {
        for (int i = 0; i < tabbedPane.getTabCount(); i++) {
            tabbedPane.setEnabledAt(i, enabled);
        }
    }

    // TAB 1: Tracking Tab
    private void buildTabTracking() {
        tabTracking = new JPanel(new BorderLayout(5, 5));
        tabTracking.setBackground(ModernTheme.BG_MAIN);

        // Search Bar Panel
        JPanel searchBar = new JPanel(new FlowLayout(FlowLayout.LEFT, 10, 10));
        searchBar.setOpaque(false);

        JLabel lblSearch = new JLabel("Enter Tracking Number:");
        ModernTheme.styleComponent(lblSearch);
        lblSearch.setFont(ModernTheme.FONT_BODY_BOLD);
        searchBar.add(lblSearch);

        tfTrackingNum = new JTextField("VĐ-HN-HCMC-001", 20);
        ModernTheme.styleTextField(tfTrackingNum);
        searchBar.add(tfTrackingNum);

        btnSearch = new JButton(" Search Journey ");
        ModernTheme.styleButton(btnSearch, ModernTheme.ACCENT_BLUE, java.awt.Color.WHITE);
        searchBar.add(btnSearch);

        btnSearch.addActionListener(e -> searchTracking());

        // Package Details Info Panel
        lblPackageDetails = new JLabel("Package Details: Please search a tracking number");
        lblPackageDetails.setFont(ModernTheme.FONT_BODY_ITALIC);
        lblPackageDetails.setForeground(ModernTheme.FG_TEXT);
        lblPackageDetails.setBorder(BorderFactory.createEmptyBorder(0, 15, 5, 0));

        JPanel northPanel = new JPanel(new BorderLayout());
        northPanel.setOpaque(false);
        northPanel.add(searchBar, BorderLayout.NORTH);
        northPanel.add(lblPackageDetails, BorderLayout.SOUTH);
        tabTracking.add(northPanel, BorderLayout.NORTH);

        // Table
        String[] cols = {"Event Time", "Status", "Location Context", "Courier Notes"};
        modelTracking = new DefaultTableModel(cols, 0) {
            @Override
            public boolean isCellEditable(int row, int col) { return false; }
        };
        tblTracking = new JTable(modelTracking);
        styleTable(tblTracking, "tracking");

        JScrollPane scrollPane = new JScrollPane(tblTracking);
        scrollPane.getViewport().setBackground(ModernTheme.BG_CARD);
        scrollPane.setBorder(BorderFactory.createLineBorder(ModernTheme.BG_CARD));
        tabTracking.add(scrollPane, BorderLayout.CENTER);
    }

    private void searchTracking() {
        String trackingNum = tfTrackingNum.getText().trim();
        if (trackingNum.isEmpty()) return;

        try {
            Shipment shipment = trackingDAO.getShipmentByTrackingNumber(trackingNum);
            if (shipment == null) {
                JOptionPane.showMessageDialog(this, "Mã vận đơn không tồn tại!", "Not Found", JOptionPane.WARNING_MESSAGE);
                return;
            }

            lblPackageDetails.setText(String.format(
                    "ID: %s  |  Trạng thái: %s  |  Trọng lượng: %.1f kg  |  Đến: %s",
                    trackingNum,
                    shipment.getStatus().toUpperCase(),
                    shipment.getWeight(),
                    shipment.getDestination()
            ));
            lblPackageDetails.setForeground(ModernTheme.ACCENT_GREEN);
            lblPackageDetails.setFont(ModernTheme.FONT_BODY_BOLD);

            List<TrackingEvent> events = trackingDAO.getTrackingEvents(shipment.getId());
            modelTracking.setRowCount(0);

            for (TrackingEvent event : events) {
                modelTracking.addRow(new Object[]{
                        dateTimeFormat.format(event.getEventTime()),
                        event.getStatus().toUpperCase(),
                        event.getLocation(),
                        event.getNote()
                });
            }
        } catch (SQLException ex) {
            JOptionPane.showMessageDialog(this, "Lỗi truy vấn: " + ex.getMessage(), "Database Error", JOptionPane.ERROR_MESSAGE);
        }
    }

    // TAB 2: Invoices Tab
    private void buildTabInvoices() {
        tabInvoices = new JPanel(new BorderLayout());
        tabInvoices.setBackground(ModernTheme.BG_MAIN);
        tabInvoices.setBorder(BorderFactory.createEmptyBorder(15, 15, 15, 15));

        String[] cols = {"Tracking ID", "Customer Name", "Subtotal (đ)", "VAT Tax (đ)", "Total (đ)", "Payment Status", "Deadline"};
        modelInvoices = new DefaultTableModel(cols, 0) {
            @Override
            public boolean isCellEditable(int row, int col) { return false; }
        };
        tblInvoices = new JTable(modelInvoices);
        styleTable(tblInvoices, "invoice");

        JScrollPane scrollPane = new JScrollPane(tblInvoices);
        scrollPane.getViewport().setBackground(ModernTheme.BG_CARD);
        scrollPane.setBorder(BorderFactory.createLineBorder(ModernTheme.BG_CARD));
        tabInvoices.add(scrollPane, BorderLayout.CENTER);
    }

    private void loadInvoicesData() {
        try {
            List<Invoice> invoices = invoiceDAO.getInvoices();
            modelInvoices.setRowCount(0);
            for (Invoice inv : invoices) {
                modelInvoices.addRow(new Object[]{
                        inv.getTrackingId(),
                        inv.getCustomerName(),
                        String.format("%,.0f", inv.getSubtotal()),
                        String.format("%,.0f", inv.getTax()),
                        String.format("%,.0f", inv.getTotal()),
                        inv.getStatus().toUpperCase(),
                        dateFormat.format(inv.getDeadline())
                });
            }
        } catch (SQLException ex) {
            JOptionPane.showMessageDialog(this, "Lỗi tải hóa đơn: " + ex.getMessage(), "Database Error", JOptionPane.ERROR_MESSAGE);
        }
    }

    // TAB 3: Drivers Tab
    private void buildTabDrivers() {
        tabDrivers = new JPanel(new BorderLayout());
        tabDrivers.setBackground(ModernTheme.BG_MAIN);
        tabDrivers.setBorder(BorderFactory.createEmptyBorder(15, 15, 15, 15));

        String[] cols = {"Driver Name", "License No", "Assigned Vehicle", "Completed Legs", "In-Transit Legs", "Total Driving (Hours)"};
        modelDrivers = new DefaultTableModel(cols, 0) {
            @Override
            public boolean isCellEditable(int row, int col) { return false; }
        };
        tblDrivers = new JTable(modelDrivers);
        styleTable(tblDrivers, "driver");

        JScrollPane scrollPane = new JScrollPane(tblDrivers);
        scrollPane.getViewport().setBackground(ModernTheme.BG_CARD);
        scrollPane.setBorder(BorderFactory.createLineBorder(ModernTheme.BG_CARD));
        tabDrivers.add(scrollPane, BorderLayout.CENTER);
    }

    private void loadDriversData() {
        try {
            List<DriverWorkload> workloads = driverDAO.getDriverWorkloads();
            modelDrivers.setRowCount(0);
            for (DriverWorkload dw : workloads) {
                modelDrivers.addRow(new Object[]{
                        dw.getDriverName(),
                        dw.getLicenseNo(),
                        dw.getAssignedVehicle() != null ? dw.getAssignedVehicle() : "N/A",
                        dw.getCompletedLegs(),
                        dw.getInTransitLegs(),
                        String.format("%.1f", dw.getTotalDrivingHours())
                });
            }
        } catch (SQLException ex) {
            JOptionPane.showMessageDialog(this, "Lỗi tải tài xế: " + ex.getMessage(), "Database Error", JOptionPane.ERROR_MESSAGE);
        }
    }

    private void styleTable(JTable table, String tableType) {
        table.setBackground(ModernTheme.BG_CARD);
        table.setForeground(ModernTheme.FG_TEXT);
        table.setGridColor(ModernTheme.BG_MAIN);
        table.setRowHeight(25);
        table.setFont(ModernTheme.FONT_BODY);

        // Header Styling
        JTableHeader header = table.getTableHeader();
        header.setBackground(ModernTheme.BG_MAIN);
        header.setForeground(ModernTheme.ACCENT_BLUE);
        header.setFont(ModernTheme.FONT_HEADER);
        header.setReorderingAllowed(false);
        header.setPreferredSize(new Dimension(100, 30));

        // Custom Cell Renderer
        ModernTheme.CustomTableCellRenderer renderer = new ModernTheme.CustomTableCellRenderer(tableType);
        for (int i = 0; i < table.getColumnCount(); i++) {
            table.getColumnModel().getColumn(i).setCellRenderer(renderer);
        }
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> {
            LogisticsGUI frame = new LogisticsGUI();
            frame.setVisible(true);
        });
    }
}
