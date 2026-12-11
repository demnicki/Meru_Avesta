/*

*/

CREATE OR REPLACE VIEW ma_v_user_rooms AS
SELECT 
    g.user_id user_id,
    r.room_id room_id,
    r.room_name room_name,
    nvl(p.posts_count, 0) posts_count
FROM 
    ma_t_rooms r
JOIN 
    ma_t_guests_room g ON r.room_id = g.room_id
LEFT JOIN (
    SELECT room_id, count(post_id) posts_count
    FROM ma_t_posts
    GROUP BY room_id
) p ON r.room_id = p.room_id;