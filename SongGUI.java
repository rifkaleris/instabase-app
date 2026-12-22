import java.awt.*;
import java.sql.SQLIntegrityConstraintViolationException;
import java.util.List;
import javax.swing.*;
import javax.swing.table.DefaultTableModel;

public class SongGUI extends JFrame {
    private final SongDAO dao = new SongDAO();
    private final JTextField tfTitle = new JTextField();
    private final JTextField tfArtist = new JTextField();
    private final JTextField tfDuration = new JTextField();
    private final JTextField tfUrl = new JTextField();
    private final DefaultTableModel model = new DefaultTableModel(
            new String[]{"ID", "Judul", "Artis", "Durasi (detik)", "URL"}, 0);
    private final JTable table = new JTable(model);
    private final JPanel buttons = new JPanel();

    // Tugas database yang boleh melempar error
    interface DbTask {
        void run() throws Exception;
    }

    public SongGUI() {
        super("InstaBase - CRUD Song");

        JPanel form = new JPanel(new GridLayout(4, 2, 5, 5));
        form.add(new JLabel("Judul:"));
        form.add(tfTitle);
        form.add(new JLabel("Artis:"));
        form.add(tfArtist);
        form.add(new JLabel("Durasi (detik):"));
        form.add(tfDuration);
        form.add(new JLabel("Audio URL (opsional):"));
        form.add(tfUrl);

        addButton("Add", () -> save(-1));
        addButton("Update", () -> {
            int id = selectedId();
            if (id != -1) save(id);
        });
        addButton("Delete", () -> {
            int id = selectedId();
            if (id != -1) runInThread(() -> dao.delete(id));
        });
        addButton("Refresh", () -> runInThread(() -> {}));

        add(form, BorderLayout.NORTH);
        add(new JScrollPane(table), BorderLayout.CENTER);
        add(buttons, BorderLayout.SOUTH);

        // klik baris -> isi form
        table.getSelectionModel().addListSelectionListener(e -> {
            int row = table.getSelectedRow();
            if (row >= 0) {
                tfTitle.setText(cell(row, 1));
                tfArtist.setText(cell(row, 2));
                tfDuration.setText(cell(row, 3));
                tfUrl.setText(cell(row, 4));
            }
        });

        setSize(800, 500);
        setDefaultCloseOperation(EXIT_ON_CLOSE);
        setLocationRelativeTo(null);
        runInThread(() -> {}); // muat data awal
    }

    private void addButton(String text, Runnable action) {
        JButton b = new JButton(text);
        b.addActionListener(e -> action.run());
        buttons.add(b);
    }

    private String cell(int row, int col) {
        Object value = model.getValueAt(row, col);
        return value == null ? "" : value.toString();
    }

    private int selectedId() {
        int row = table.getSelectedRow();
        if (row == -1) {
            message("Pilih baris dulu");
            return -1;
        }
        return (int) model.getValueAt(row, 0);
    }

    // id -1 = tambah baru, selain itu update
    private void save(int id) {
        String title = tfTitle.getText().trim();
        String artist = tfArtist.getText().trim();
        String url = tfUrl.getText().trim().isEmpty() ? null : tfUrl.getText().trim();
        int duration;
        try {
            duration = Integer.parseInt(tfDuration.getText().trim());
        } catch (NumberFormatException e) {
            message("Durasi harus angka");
            return;
        }
        if (title.isEmpty() || artist.isEmpty() || duration <= 0) {
            message("Judul, artis, dan durasi (> 0) wajib diisi");
            return;
        }
        if (id == -1) {
            runInThread(() -> dao.insert(title, artist, duration, url));
        } else {
            runInThread(() -> dao.update(id, title, artist, duration, url));
        }
    }

    // INTI THREAD: query jalan di thread lain supaya GUI tidak macet
    private void runInThread(DbTask task) {
        setButtons(false);
        Runnable job = () -> {
            try {
                task.run();
                List<Song> list = dao.getAll();
                System.out.println("Query jalan di: " + Thread.currentThread().getName());
                SwingUtilities.invokeLater(() -> showData(list));
            } catch (SQLIntegrityConstraintViolationException ex) {
                SwingUtilities.invokeLater(() ->
                        message("Gagal: melanggar aturan database, mis. lagu masih dipakai di Post"));
            } catch (Exception ex) {
                SwingUtilities.invokeLater(() -> message("Error: " + ex.getMessage()));
            } finally {
                SwingUtilities.invokeLater(() -> setButtons(true));
            }
        };
        new Thread(job, "thread-database").start();
    }

    private void showData(List<Song> list) {
        model.setRowCount(0);
        for (Song s : list) {
            model.addRow(new Object[]{s.id, s.title, s.artist, s.duration, s.url});
        }
        for (JTextField tf : new JTextField[]{tfTitle, tfArtist, tfDuration, tfUrl}) {
            tf.setText("");
        }
    }

    private void setButtons(boolean on) {
        for (Component b : buttons.getComponents()) b.setEnabled(on);
    }

    private void message(String text) {
        JOptionPane.showMessageDialog(this, text);
    }

    public static void main(String[] args) {
        SwingUtilities.invokeLater(() -> new SongGUI().setVisible(true));
    }
}
