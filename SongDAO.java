import java.sql.*;
import java.util.*;

// Semua query ke database ada di sini
public class SongDAO {
    private static final String URL = "jdbc:mysql://localhost:3306/instabase";
    private static final String USER = "root";
    private static final String PASS = "";

    private Connection connect() throws SQLException {
        return DriverManager.getConnection(URL, USER, PASS);
    }

    // CREATE (song_id bukan AUTO_INCREMENT, jadi dihitung: id terbesar + 1)
    public void insert(String title, String artist, int duration, String url) throws SQLException {
        String sql = "INSERT INTO Song (song_id, song_title, artist_name, duration, audio_url) "
                   + "SELECT COALESCE(MAX(song_id), 0) + 1, ?, ?, ?, ? FROM Song";
        try (Connection c = connect(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, title);
            ps.setString(2, artist);
            ps.setInt(3, duration);
            ps.setString(4, url);
            ps.executeUpdate();
        }
    }

    // READ
    public List<Song> getAll() throws SQLException {
        List<Song> list = new ArrayList<>();
        String sql = "SELECT * FROM Song ORDER BY song_id";
        try (Connection c = connect();
             PreparedStatement ps = c.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(new Song(rs.getInt("song_id"), rs.getString("song_title"),
                        rs.getString("artist_name"), rs.getInt("duration"),
                        rs.getString("audio_url")));
            }
        }
        return list;
    }

    // UPDATE
    public void update(int id, String title, String artist, int duration, String url) throws SQLException {
        String sql = "UPDATE Song SET song_title = ?, artist_name = ?, duration = ?, audio_url = ? "
                   + "WHERE song_id = ?";
        try (Connection c = connect(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setString(1, title);
            ps.setString(2, artist);
            ps.setInt(3, duration);
            ps.setString(4, url);
            ps.setInt(5, id);
            ps.executeUpdate();
        }
    }

    // DELETE
    public void delete(int id) throws SQLException {
        String sql = "DELETE FROM Song WHERE song_id = ?";
        try (Connection c = connect(); PreparedStatement ps = c.prepareStatement(sql)) {
            ps.setInt(1, id);
            ps.executeUpdate();
        }
    }
}
