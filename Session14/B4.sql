create database ss14_b4;
use ss14_b4;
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

alter table posts
add column comments_count int default 0;

delimiter //
create procedure sp_post_comment(
    in p_post_id int,
    in p_user_id int,
    in p_content text
)
begin
    declare exit handler for sqlexception
        begin
            rollback to after_insert;
            commit;
        end;
    start transaction;
    insert into comments(post_id, user_id, content)
    values(p_post_id, p_user_id, p_content);
    savepoint after_insert;
    update posts
    set comments_count = comments_count + 1
    where post_id = p_post_id;
    commit;
end //
delimiter ;

insert into users(username)
values('user1'),
      ('user2');
insert into posts(user_id, content)
values(1, 'Bài viết transaction');
call sp_post_comment(1, 2, 'Bình luận thành công');
select * from comments;
select post_id, comments_count from posts;

call sp_post_comment(999, 2, 'Bình luận');
select * from comments;
select post_id, comments_count from posts;