package com.logistics.gui;

import java.awt.Color;
import java.awt.Component;
import java.awt.Font;
import javax.swing.BorderFactory;
import javax.swing.JButton;
import javax.swing.JComponent;
import javax.swing.JLabel;
import javax.swing.JTable;
import javax.swing.JTextField;
import javax.swing.table.DefaultTableCellRenderer;

public class ModernTheme {
    public static final Color BG_MAIN = new Color(0x1e, 0x1e, 0x24);      // Nền chính tối
    public static final Color BG_CARD = new Color(0x2b, 0x2b, 0x36);      // Nền thẻ/bảng
    public static final Color FG_TEXT = new Color(0xf0, 0xf0, 0xf5);      // Chữ trắng sáng
    public static final Color ACCENT_BLUE = new Color(0x00, 0xad, 0xb5);  // Xanh Neon
    public static final Color ACCENT_RED = new Color(0xff, 0x2e, 0x63);   // Đỏ Neon
    public static final Color ACCENT_GREEN = new Color(0x23, 0xc5, 0x8f); // Xanh lục
    public static final Color ACCENT_ORANGE = new Color(0xff, 0xaa, 0x00);// Cam

    public static final Font FONT_TITLE = new Font("Segoe UI", Font.BOLD, 18);
    public static final Font FONT_HEADER = new Font("Segoe UI", Font.BOLD, 12);
    public static final Font FONT_BODY = new Font("Segoe UI", Font.PLAIN, 12);
    public static final Font FONT_BODY_BOLD = new Font("Segoe UI", Font.BOLD, 12);
    public static final Font FONT_BODY_ITALIC = new Font("Segoe UI", Font.ITALIC, 12);

    public static void styleComponent(JComponent c) {
        c.setBackground(BG_MAIN);
        c.setForeground(FG_TEXT);
        c.setFont(FONT_BODY);
        if (c instanceof JLabel) {
            c.setOpaque(false);
        }
    }

    public static void styleTextField(JTextField tf) {
        tf.setBackground(BG_CARD);
        tf.setForeground(FG_TEXT);
        tf.setCaretColor(FG_TEXT);
        tf.setFont(FONT_BODY);
        tf.setBorder(BorderFactory.createLineBorder(BG_MAIN, 1));
    }

    public static void styleButton(JButton btn, Color bg, Color fg) {
        btn.setOpaque(true);
        btn.setContentAreaFilled(true);
        btn.setBorderPainted(false);
        btn.setBackground(bg);
        btn.setForeground(fg);
        btn.setFont(FONT_BODY_BOLD);
        btn.setFocusPainted(false);
        btn.setBorder(BorderFactory.createEmptyBorder(6, 14, 6, 14));
    }

    // Custom Table Cell Renderer to apply Dark Mode styling & conditional colors
    public static class CustomTableCellRenderer extends DefaultTableCellRenderer {
        private final String tableType; // "tracking", "invoice", "driver"

        public CustomTableCellRenderer(String tableType) {
            this.tableType = tableType;
            setOpaque(true);
        }

        @Override
        public Component getTableCellRendererComponent(JTable table, Object value,
                boolean isSelected, boolean hasFocus, int row, int column) {
            
            Component cell = super.getTableCellRendererComponent(table, value, isSelected, hasFocus, row, column);
            cell.setFont(FONT_BODY);
            
            if (isSelected) {
                cell.setBackground(ACCENT_BLUE);
                cell.setForeground(BG_MAIN);
            } else {
                cell.setBackground(BG_CARD);
                cell.setForeground(FG_TEXT);
                
                // Row-based or column-based foreground colors depending on data values
                try {
                    if ("tracking".equals(tableType)) {
                        // The status is at column 1 (Event Time, Status, Location Context, Courier Notes)
                        String status = (String) table.getValueAt(row, 1);
                        if (status != null) {
                            status = status.toUpperCase();
                            if (status.contains("THAT_LAC")) {
                                cell.setForeground(ACCENT_RED);
                            } else if (status.contains("HOAN_HANG")) {
                                cell.setForeground(ACCENT_ORANGE);
                            } else if (status.contains("DA_GIAO")) {
                                cell.setForeground(ACCENT_GREEN);
                            }
                        }
                    } else if ("invoice".equals(tableType)) {
                        // The status is at column 5 (Tracking ID, Customer, Subtotal, Tax, Total, Status, Deadline)
                        String status = (String) table.getValueAt(row, 5);
                        if (status != null) {
                            status = status.toUpperCase();
                            if (status.contains("DA_THANH_TOAN")) {
                                cell.setForeground(ACCENT_GREEN);
                            } else if (status.contains("CHUA_THANH_TOAN")) {
                                cell.setForeground(ACCENT_ORANGE);
                            } else if (status.contains("QUA_HAN")) {
                                cell.setForeground(ACCENT_RED);
                            }
                        }
                    } else if ("driver".equals(tableType)) {
                        // Color row if in-transit legs (column 4) > 0
                        Object legsObj = table.getValueAt(row, 4);
                        if (legsObj != null) {
                            int runningLegs = 0;
                            if (legsObj instanceof Integer) {
                                runningLegs = (Integer) legsObj;
                            } else {
                                runningLegs = Integer.parseInt(legsObj.toString());
                            }
                            if (runningLegs > 0) {
                                cell.setForeground(ACCENT_BLUE);
                            }
                        }
                    }
                } catch (Exception e) {
                    // Fallback to default foreground if parsing errors occur
                    cell.setForeground(FG_TEXT);
                }
            }
            return cell;
        }
    }
}
