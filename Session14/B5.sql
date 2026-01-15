create database ss14_b5;
use ss14_b5;
create table users(
    user_id int primary key auto_increment,
    username varchar(50) not null,
    post_count int default 0
);
create table posts(
    post_id int primary key auto_increment,
    user_id int not null,
    foreign key(user_id) references users(user_id) ,
    content text not null,
    created_at datetime default current_timestamp
);
create table comments(
    comment_id int primary key auto_increment,
    post_id int not null,
    foreign key(post_id) references posts(post_id),
    user_id int not null,
    foreign key(user_id) references users(user_id),
    content text not null,
    created_at datetime default current_timestamp
);

create table likes(
    like_id int primary key auto_increment,
    post_id int not null,
    constraint fk_likes_posts foreign key(post_id) references posts(post_id),
    user_id int not null,
    constraint fk_likes_users foreign key(user_id) references users(user_id)
);

create table delete_log(
    log_id int primary key auto_increment,
    post_id int not null,
    delete_at datetime default current_timestamp,
    deleted_by int not null
);

delimiter //
create procedure sp_delete_post(
    in p_post_id int,
    in p_user_id int
)
begin
    declare v_owner_id int;
    start transaction;
    select user_id into v_owner_id from posts
    where post_id = p_post_id;

    if v_owner_id is null or v_owner_id <> p_user_id then
        rollback;
    else
        delete from likes
        where post_id = p_post_id;

        delete from comments
        where post_id = p_post_id;

        delete from posts
        where post_id = p_post_id;

        update users
            set post_count = post_count - 1
        where user_id = p_user_id;

        insert into delete_log(post_id, deleted_by)
        values(p_post_id, p_user_id);
        commit;
    end if;
end //
delimiter ;

insert into users(username, post_count)
values ('user1', 1),
       ('user2', 0);

insert into posts(user_id, content)
values (1, 'Bài viết cần xóa');

insert into comments(post_id, user_id, content)
values (1, 2, 'Comment 1'),
       (1, 2, 'Comment 2');

insert into likes(post_id, user_id)
values (1, 2),
       (1, 1);
call sp_delete_post(1, 1);
select * from posts;
select * from comments;
select * from likes;
select * from users;
select * from delete_log;

call sp_delete_post(1, 2);
select * from posts;
select * from delete_log;