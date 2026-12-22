-- InstaBase 3NF database | MySQL 8.0+
-- Based on the 17-table structure in the InstaBase PDF.
CREATE DATABASE IF NOT EXISTS instabase;
USE instabase;
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS Notifications, Highlight_Post, Comment_Activity, Like_Activity,
Repost_Activity, Tag_Activity, User_Follow, Text_Post, Image_Post, Story_Post,
Message, Activity, Post, Highlight, Conversation, Song, `User`;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE `User` (
 user_id INT PRIMARY KEY, username VARCHAR(50) NOT NULL UNIQUE,
 password VARCHAR(255) NOT NULL, fullname VARCHAR(100) NOT NULL,
 email_address VARCHAR(120) NOT NULL UNIQUE, bio TEXT NULL,
 profile_pic_url VARCHAR(255) NULL, account_privacy_status BOOLEAN NOT NULL,
 account_creation_date DATETIME NOT NULL
) ENGINE=InnoDB;

CREATE TABLE Song (
 song_id INT PRIMARY KEY, song_title VARCHAR(150) NOT NULL,
 artist_name VARCHAR(120) NOT NULL, duration INT NOT NULL,
 audio_url VARCHAR(255) NULL
) ENGINE=InnoDB;

CREATE TABLE Conversation (
 conversation_id INT PRIMARY KEY, user1_id INT NOT NULL, user2_id INT NOT NULL,
 creation_timestamp DATETIME NOT NULL,
 FOREIGN KEY (user1_id) REFERENCES `User`(user_id),
 FOREIGN KEY (user2_id) REFERENCES `User`(user_id)
) ENGINE=InnoDB;

CREATE TABLE Post (
 post_id INT PRIMARY KEY, user_id INT NOT NULL, song_id INT NULL,
 post_type ENUM('text','image','story') NOT NULL, caption TEXT NULL,
 creation_timestamp DATETIME NOT NULL,
 FOREIGN KEY (user_id) REFERENCES `User`(user_id),
 FOREIGN KEY (song_id) REFERENCES Song(song_id)
) ENGINE=InnoDB;

CREATE TABLE Activity (
 activity_id INT PRIMARY KEY, user_id INT NOT NULL,
 activity_type ENUM('comment','like','repost','tag','follow') NOT NULL,
 activity_timestamp DATETIME NOT NULL,
 FOREIGN KEY (user_id) REFERENCES `User`(user_id)
) ENGINE=InnoDB;

CREATE TABLE Message (
 message_id INT PRIMARY KEY, conversation_id INT NOT NULL,
 sender_user_id INT NOT NULL, message_content TEXT NOT NULL,
 sent_timestamp DATETIME NOT NULL,
 FOREIGN KEY (conversation_id) REFERENCES Conversation(conversation_id),
 FOREIGN KEY (sender_user_id) REFERENCES `User`(user_id)
) ENGINE=InnoDB;

CREATE TABLE Text_Post (
 post_id INT PRIMARY KEY, text_content TEXT NOT NULL,
 FOREIGN KEY (post_id) REFERENCES Post(post_id)
) ENGINE=InnoDB;

CREATE TABLE Image_Post (
 post_id INT PRIMARY KEY, image_url VARCHAR(255) NOT NULL,
 FOREIGN KEY (post_id) REFERENCES Post(post_id)
) ENGINE=InnoDB;

CREATE TABLE Story_Post (
 post_id INT PRIMARY KEY, media_url VARCHAR(255) NOT NULL,
 expiration_timestamp DATETIME NOT NULL,
 FOREIGN KEY (post_id) REFERENCES Post(post_id)
) ENGINE=InnoDB;

CREATE TABLE Comment_Activity (
 comment_id INT PRIMARY KEY, activity_id INT NOT NULL UNIQUE,
 post_id INT NOT NULL, parent_comment_id INT NULL,
 comment_content TEXT NOT NULL, creation_timestamp DATETIME NOT NULL,
 FOREIGN KEY (activity_id) REFERENCES Activity(activity_id),
 FOREIGN KEY (post_id) REFERENCES Post(post_id),
 FOREIGN KEY (parent_comment_id) REFERENCES Comment_Activity(comment_id)
) ENGINE=InnoDB;

CREATE TABLE Like_Activity (
 activity_id INT PRIMARY KEY, post_id INT NOT NULL,
 FOREIGN KEY (activity_id) REFERENCES Activity(activity_id),
 FOREIGN KEY (post_id) REFERENCES Post(post_id)
) ENGINE=InnoDB;

CREATE TABLE Repost_Activity (
 activity_id INT PRIMARY KEY, post_id INT NOT NULL,
 FOREIGN KEY (activity_id) REFERENCES Activity(activity_id),
 FOREIGN KEY (post_id) REFERENCES Post(post_id)
) ENGINE=InnoDB;

CREATE TABLE Tag_Activity (
 activity_id INT PRIMARY KEY, tagged_user_id INT NOT NULL, post_id INT NOT NULL,
 FOREIGN KEY (activity_id) REFERENCES Activity(activity_id),
 FOREIGN KEY (tagged_user_id) REFERENCES `User`(user_id),
 FOREIGN KEY (post_id) REFERENCES Post(post_id)
) ENGINE=InnoDB;

CREATE TABLE User_Follow (
 activity_id INT PRIMARY KEY, followed_user_id INT NOT NULL,
 FOREIGN KEY (activity_id) REFERENCES Activity(activity_id),
 FOREIGN KEY (followed_user_id) REFERENCES `User`(user_id)
) ENGINE=InnoDB;

CREATE TABLE Notifications (
 notification_id INT PRIMARY KEY, recipient_user_id INT NOT NULL,
 activity_id INT NOT NULL,
 notification_type ENUM('comment','like','repost','tag','follow') NOT NULL,
 read_status BOOLEAN NOT NULL, creation_timestamp DATETIME NOT NULL,
 FOREIGN KEY (recipient_user_id) REFERENCES `User`(user_id),
 FOREIGN KEY (activity_id) REFERENCES Activity(activity_id)
) ENGINE=InnoDB;

CREATE TABLE Highlight (
 highlight_id INT PRIMARY KEY, user_id INT NOT NULL, title VARCHAR(100) NOT NULL,
 cover_image_url VARCHAR(255) NULL,
 FOREIGN KEY (user_id) REFERENCES `User`(user_id)
) ENGINE=InnoDB;

CREATE TABLE Highlight_Post (
 highlight_id INT NOT NULL, post_id INT NOT NULL,
 PRIMARY KEY (highlight_id, post_id),
 FOREIGN KEY (highlight_id) REFERENCES Highlight(highlight_id),
 FOREIGN KEY (post_id) REFERENCES Post(post_id)
) ENGINE=InnoDB;

INSERT INTO `User` VALUES
(1,'andini.p','hash_demo_001','Andini Putri','andini@example.com','Photography enthusiast and weekend traveler.','https://instabase.example/profiles/1.jpg',FALSE,'2025-01-02 08:00:00'),
(2,'bima.p','hash_demo_002','Bima Pratama','bima@example.com','Learning new things every day.','https://instabase.example/profiles/2.jpg',TRUE,'2025-02-03 08:00:00'),
(3,'citra.a','hash_demo_003','Citra Ayuning','citra@example.com',NULL,NULL,FALSE,'2025-03-04 08:00:00'),
(4,'dimas.r','hash_demo_004','Dimas Ramadhan','dimas@example.com','Coffee, books, and meaningful conversations.','https://instabase.example/profiles/4.jpg',FALSE,'2025-04-05 08:00:00'),
(5,'elisa.n','hash_demo_005','Elisa Nuraini','elisa@example.com','Sharing little moments from life.','https://instabase.example/profiles/5.jpg',TRUE,'2025-05-06 08:00:00'),
(6,'flora.m','hash_demo_006','Flora Maharani','flora@example.com',NULL,'https://instabase.example/profiles/6.jpg',FALSE,'2025-06-07 08:00:00'),
(7,'gilang.p','hash_demo_007','Gilang Prakoso','gilang@example.com','Technology, sports, and coffee.','https://instabase.example/profiles/7.jpg',FALSE,'2025-07-08 08:00:00'),
(8,'hania.s','hash_demo_008','Hania Safitri','hania@example.com','Small moments, big memories.','https://instabase.example/profiles/8.jpg',TRUE,'2025-08-09 08:00:00'),
(9,'irfan.a','hash_demo_009','Irfan Akbar','irfan@example.com','Designing and building creative things.','https://instabase.example/profiles/9.jpg',FALSE,'2025-09-10 08:00:00'),
(10,'jasmine.k','hash_demo_010','Jasmine Kirana','jasmine@example.com','Art is everywhere if you look closely.','https://instabase.example/profiles/10.jpg',FALSE,'2025-10-11 08:00:00'),
(11,'kevin.d','hash_demo_011','Kevin Darma','kevin@example.com','Exploring new places.','https://instabase.example/profiles/11.jpg',TRUE,'2025-11-12 08:00:00'),
(12,'laila.f','hash_demo_012','Laila Febriani','laila@example.com','Books, music, and peaceful mornings.','https://instabase.example/profiles/12.jpg',FALSE,'2025-12-13 08:00:00');

INSERT INTO Song VALUES
(1,'Golden Hour','JVKE',209,'https://instabase.example/audio/1.mp3'),
(2,'Until I Found You','Stephen Sanchez',157,'https://instabase.example/audio/2.mp3'),
(3,'Super Shy','NewJeans',154,'https://instabase.example/audio/3.mp3'),
(4,'Daylight','David Kushner',212,'https://instabase.example/audio/4.mp3'),
(5,'Here With Me','d4vd',242,'https://instabase.example/audio/5.mp3'),
(6,'Those Eyes','New West',220,NULL),
(7,'Best Part','Daniel Caesar ft. H.E.R.',209,'https://instabase.example/audio/7.mp3'),
(8,'Every Summertime','NIKI',215,'https://instabase.example/audio/8.mp3'),
(9,'Photograph','Ed Sheeran',258,NULL),
(10,'Yellow','Coldplay',266,'https://instabase.example/audio/10.mp3');

INSERT INTO Conversation VALUES
(1,1,2,'2026-01-01 10:00:00'),(2,2,3,'2026-01-02 10:00:00'),
(3,3,4,'2026-01-03 10:00:00'),(4,4,5,'2026-01-04 10:00:00'),
(5,5,6,'2026-01-05 10:00:00'),(6,6,7,'2026-01-06 10:00:00'),
(7,7,8,'2026-01-07 10:00:00'),(8,8,9,'2026-01-08 10:00:00'),
(9,9,10,'2026-01-09 10:00:00'),(10,10,11,'2026-01-10 10:00:00');

INSERT INTO Post VALUES
(1,1,1,'image','A quiet morning worth remembering.','2026-02-01 08:15:00'),
(2,2,2,'image',NULL,'2026-02-02 09:15:00'),
(3,3,NULL,'image','Finding beauty in ordinary moments.','2026-02-03 10:15:00'),
(4,4,4,'image','Weekend plans with good company.','2026-02-04 11:15:00'),
(5,5,5,'image',NULL,'2026-02-05 12:15:00'),
(6,6,NULL,'image','A little sunshine makes everything better.','2026-02-06 13:15:00'),
(7,7,7,'image','Building something new today.','2026-02-07 14:15:00'),
(8,8,8,'image',NULL,'2026-02-08 15:15:00'),
(9,9,NULL,'image','Art is everywhere if you look closely.','2026-02-09 16:15:00'),
(10,10,10,'image','Today’s favorite view.','2026-02-10 17:15:00'),
(11,1,1,'text',NULL,'2026-02-11 08:15:00'),
(12,2,NULL,'text',NULL,'2026-02-12 09:15:00'),
(13,3,3,'text','What inspires you to create?','2026-02-13 10:15:00'),
(14,4,4,'text','Ideas become real when we work on them.','2026-02-14 11:15:00'),
(15,5,NULL,'text',NULL,'2026-02-15 12:15:00'),
(16,6,6,'text','Consistency matters more than perfection.','2026-02-16 13:15:00'),
(17,7,7,'text','Take time to appreciate little things.','2026-02-17 14:15:00'),
(18,8,NULL,'text',NULL,'2026-02-18 15:15:00'),
(19,9,9,'text','Learning never has an endpoint.','2026-02-19 16:15:00'),
(20,10,10,'text','Choose kindness whenever possible.','2026-02-20 17:15:00'),
(21,1,1,'story','A moment from my day.','2026-02-21 08:15:00'),
(22,2,NULL,'story',NULL,'2026-02-22 09:15:00'),
(23,3,3,'story','Enjoying the weekend atmosphere.','2026-02-23 10:15:00'),
(24,4,4,'story','Working on a new project.','2026-02-24 11:15:00'),
(25,5,NULL,'story',NULL,'2026-02-25 12:15:00'),
(26,6,6,'story','A little update for everyone.','2026-02-26 13:15:00'),
(27,7,7,'story','Currently listening to this song.','2026-02-27 14:15:00'),
(28,8,NULL,'story',NULL,'2026-02-28 15:15:00'),
(29,9,9,'story','Sharing a happy moment.','2026-03-01 16:15:00'),
(30,10,10,'story','See you on the next adventure.','2026-03-02 17:15:00');

INSERT INTO Image_Post VALUES
(1,'https://instabase.example/images/1.jpg'),(2,'https://instabase.example/images/2.jpg'),
(3,'https://instabase.example/images/3.jpg'),(4,'https://instabase.example/images/4.jpg'),
(5,'https://instabase.example/images/5.jpg'),(6,'https://instabase.example/images/6.jpg'),
(7,'https://instabase.example/images/7.jpg'),(8,'https://instabase.example/images/8.jpg'),
(9,'https://instabase.example/images/9.jpg'),(10,'https://instabase.example/images/10.jpg');

INSERT INTO Text_Post VALUES
(11,'Today is a good day to start again.'),
(12,'Small steps lead to meaningful progress.'),
(13,'Keep your curiosity alive.'),
(14,'What inspires you to create?'),
(15,'Make room for new experiences.'),
(16,'Consistency matters more than perfection.'),
(17,'A simple idea can become something great.'),
(18,'Take time to appreciate the little things.'),
(19,'Learning never has an endpoint.'),
(20,'Choose kindness whenever possible.');

INSERT INTO Story_Post VALUES
(21,'https://instabase.example/stories/21.mp4','2026-03-22 23:59:00'),
(22,'https://instabase.example/stories/22.mp4','2026-03-23 23:59:00'),
(23,'https://instabase.example/stories/23.mp4','2026-03-24 23:59:00'),
(24,'https://instabase.example/stories/24.mp4','2026-03-25 23:59:00'),
(25,'https://instabase.example/stories/25.mp4','2026-03-26 23:59:00'),
(26,'https://instabase.example/stories/26.mp4','2026-03-27 23:59:00'),
(27,'https://instabase.example/stories/27.mp4','2026-03-28 23:59:00'),
(28,'https://instabase.example/stories/28.mp4','2026-03-29 23:59:00'),
(29,'https://instabase.example/stories/29.mp4','2026-03-30 23:59:00'),
(30,'https://instabase.example/stories/30.mp4','2026-03-31 23:59:00');

INSERT INTO Activity VALUES
(1,1,'comment','2026-03-01 09:00:00'),(2,2,'comment','2026-03-02 09:00:00'),
(3,3,'comment','2026-03-03 09:00:00'),(4,4,'comment','2026-03-04 09:00:00'),
(5,5,'comment','2026-03-05 09:00:00'),(6,6,'comment','2026-03-06 09:00:00'),
(7,7,'comment','2026-03-07 09:00:00'),(8,8,'comment','2026-03-08 09:00:00'),
(9,9,'comment','2026-03-09 09:00:00'),(10,10,'comment','2026-03-10 09:00:00'),
(11,1,'like','2026-03-01 10:00:00'),(12,2,'like','2026-03-02 10:00:00'),
(13,3,'like','2026-03-03 10:00:00'),(14,4,'like','2026-03-04 10:00:00'),
(15,5,'like','2026-03-05 10:00:00'),(16,6,'like','2026-03-06 10:00:00'),
(17,7,'like','2026-03-07 10:00:00'),(18,8,'like','2026-03-08 10:00:00'),
(19,9,'like','2026-03-09 10:00:00'),(20,10,'like','2026-03-10 10:00:00'),
(21,1,'repost','2026-03-01 11:00:00'),(22,2,'repost','2026-03-02 11:00:00'),
(23,3,'repost','2026-03-03 11:00:00'),(24,4,'repost','2026-03-04 11:00:00'),
(25,5,'repost','2026-03-05 11:00:00'),(26,6,'repost','2026-03-06 11:00:00'),
(27,7,'repost','2026-03-07 11:00:00'),(28,8,'repost','2026-03-08 11:00:00'),
(29,9,'repost','2026-03-09 11:00:00'),(30,10,'repost','2026-03-10 11:00:00'),
(31,1,'tag','2026-03-01 12:00:00'),(32,2,'tag','2026-03-02 12:00:00'),
(33,3,'tag','2026-03-03 12:00:00'),(34,4,'tag','2026-03-04 12:00:00'),
(35,5,'tag','2026-03-05 12:00:00'),(36,6,'tag','2026-03-06 12:00:00'),
(37,7,'tag','2026-03-07 12:00:00'),(38,8,'tag','2026-03-08 12:00:00'),
(39,9,'tag','2026-03-09 12:00:00'),(40,10,'tag','2026-03-10 12:00:00'),
(41,1,'follow','2026-03-01 13:00:00'),(42,2,'follow','2026-03-02 13:00:00'),
(43,3,'follow','2026-03-03 13:00:00'),(44,4,'follow','2026-03-04 13:00:00'),
(45,5,'follow','2026-03-05 13:00:00'),(46,6,'follow','2026-03-06 13:00:00'),
(47,7,'follow','2026-03-07 13:00:00'),(48,8,'follow','2026-03-08 13:00:00'),
(49,9,'follow','2026-03-09 13:00:00'),(50,10,'follow','2026-03-10 13:00:00');

INSERT INTO Comment_Activity VALUES
(1,1,1,NULL,'Beautiful post!','2026-03-01 09:00:00'),
(2,2,2,NULL,'I love this moment.','2026-03-02 09:00:00'),
(3,3,3,1,'I totally agree.','2026-03-03 09:00:00'),
(4,4,4,NULL,'Thanks for sharing!','2026-03-04 09:00:00'),
(5,5,5,2,'Such a lovely view.','2026-03-05 09:00:00'),
(6,6,6,NULL,'This made my day.','2026-03-06 09:00:00'),
(7,7,7,4,'Absolutely inspiring.','2026-03-07 09:00:00'),
(8,8,8,NULL,'Great work!','2026-03-08 09:00:00'),
(9,9,9,6,'I agree with you.','2026-03-09 09:00:00'),
(10,10,10,NULL,'Keep it up!','2026-03-10 09:00:00');

INSERT INTO Like_Activity VALUES
(11,1),(12,2),(13,3),(14,4),(15,5),(16,6),(17,7),(18,8),(19,9),(20,10);

INSERT INTO Repost_Activity VALUES
(21,1),(22,2),(23,3),(24,4),(25,5),(26,6),(27,7),(28,8),(29,9),(30,10);

INSERT INTO Tag_Activity VALUES
(31,2,1),(32,3,2),(33,4,3),(34,5,4),(35,6,5),
(36,7,6),(37,8,7),(38,9,8),(39,10,9),(40,11,10);

INSERT INTO User_Follow VALUES
(41,2),(42,3),(43,4),(44,5),(45,6),
(46,7),(47,8),(48,9),(49,10),(50,11);

INSERT INTO Notifications VALUES
(1,2,1,'comment',FALSE,'2026-03-01 18:00:00'),
(2,3,11,'like',TRUE,'2026-03-02 18:00:00'),
(3,4,21,'repost',FALSE,'2026-03-03 18:00:00'),
(4,5,31,'tag',TRUE,'2026-03-04 18:00:00'),
(5,6,41,'follow',FALSE,'2026-03-05 18:00:00'),
(6,7,2,'comment',TRUE,'2026-03-06 18:00:00'),
(7,8,12,'like',FALSE,'2026-03-07 18:00:00'),
(8,9,22,'repost',TRUE,'2026-03-08 18:00:00'),
(9,10,32,'tag',FALSE,'2026-03-09 18:00:00'),
(10,11,42,'follow',TRUE,'2026-03-10 18:00:00');

INSERT INTO Highlight VALUES
(1,1,'Travel','https://instabase.example/highlights/1.jpg'),
(2,2,'Daily Life','https://instabase.example/highlights/2.jpg'),
(3,3,'Favorites',NULL),
(4,4,'Friends','https://instabase.example/highlights/4.jpg'),
(5,5,'Projects','https://instabase.example/highlights/5.jpg'),
(6,6,'Music','https://instabase.example/highlights/6.jpg'),
(7,7,'Food',NULL),
(8,8,'Memories','https://instabase.example/highlights/8.jpg'),
(9,9,'Campus','https://instabase.example/highlights/9.jpg'),
(10,10,'Adventures','https://instabase.example/highlights/10.jpg');

INSERT INTO Highlight_Post VALUES
(1,1),(2,2),(3,3),(4,4),(5,5),
(6,6),(7,7),(8,8),(9,9),(10,10);

INSERT INTO Message VALUES
(1,1,1,'Hi! How was your day?','2026-03-01 10:30:00'),
(2,2,2,'It was great, thanks for asking!','2026-03-02 10:30:00'),
(3,3,3,'Are you joining the event?','2026-03-03 10:30:00'),
(4,4,4,'Yes, I will be there.','2026-03-04 10:30:00'),
(5,5,5,'I found an interesting article.','2026-03-05 10:30:00'),
(6,6,6,'Could you send me the link?','2026-03-06 10:30:00'),
(7,7,7,'Sure, I will share it soon.','2026-03-07 10:30:00'),
(8,8,8,'Thanks a lot!','2026-03-08 10:30:00'),
(9,9,9,'Let us catch up this weekend.','2026-03-09 10:30:00'),
(10,10,10,'Sounds like a plan!','2026-03-10 10:30:00');

-- Row-count verification for all 17 tables
SELECT 'User' table_name, COUNT(*) total_rows FROM `User`
UNION ALL SELECT 'Song', COUNT(*) FROM Song
UNION ALL SELECT 'Conversation', COUNT(*) FROM Conversation
UNION ALL SELECT 'Message', COUNT(*) FROM Message
UNION ALL SELECT 'Post', COUNT(*) FROM Post
UNION ALL SELECT 'Text_Post', COUNT(*) FROM Text_Post
UNION ALL SELECT 'Image_Post', COUNT(*) FROM Image_Post
UNION ALL SELECT 'Story_Post', COUNT(*) FROM Story_Post
UNION ALL SELECT 'Activity', COUNT(*) FROM Activity
UNION ALL SELECT 'Comment_Activity', COUNT(*) FROM Comment_Activity
UNION ALL SELECT 'Like_Activity', COUNT(*) FROM Like_Activity
UNION ALL SELECT 'Repost_Activity', COUNT(*) FROM Repost_Activity
UNION ALL SELECT 'Tag_Activity', COUNT(*) FROM Tag_Activity
UNION ALL SELECT 'User_Follow', COUNT(*) FROM User_Follow
UNION ALL SELECT 'Notifications', COUNT(*) FROM Notifications
UNION ALL SELECT 'Highlight', COUNT(*) FROM Highlight
UNION ALL SELECT 'Highlight_Post', COUNT(*) FROM Highlight_Post;
