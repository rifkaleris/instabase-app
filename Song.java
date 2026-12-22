// Model: satu objek = satu baris tabel Song
public class Song {
    final int id;
    final String title;
    final String artist;
    final int duration; // detik
    final String url;   // boleh null

    Song(int id, String title, String artist, int duration, String url) {
        this.id = id;
        this.title = title;
        this.artist = artist;
        this.duration = duration;
        this.url = url;
    }
}
