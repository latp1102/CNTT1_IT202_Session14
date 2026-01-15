create database ss14_b1;
use ss14_b1;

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

insert into users(username)
values('alice'),
      ('bob');
start transaction;
insert into posts(user_id, content)
values(1, 'bài viết đầu tiên của alice');
update users
set post_count = post_count + 1
where user_id = 1;
commit;
select * from posts;
select * from users;

-- th2 gây lỗi
start transaction;
insert into posts(user_id, content)
values(666, 'Bai viết lỗi');
update users
set post_count = post_count + 1
where user_id = 666;
rollback;
select * from posts;
select * from users;
