create database ss14_b2;
use ss14_b2;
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
create table likes(
    like_id int primary key auto_increment,
    post_id int not null,
    constraint fk_likes_posts foreign key(post_id) references posts(post_id),
    user_id int not null,
    constraint fk_likes_users foreign key(user_id) references users(user_id)
);
alter table posts
add column likes_count int default 0;
start transaction;
insert into likes(post_id, user_id)
values('1', '1');
update posts
set likes_count = likes_count + 1
where post_id = 1;
commit;

select * from likes;
select post_id, likes_count from posts
where post_id = 1;

-- th2 lỗi
start transaction;
insert into likes(post_id, user_id)
values(1, 1);
update posts
set likes_count = likes_count + 1
where post_id = 1;
rollback;

select * from likes;
select post_id, likes_count from posts
where post_id = 1;
