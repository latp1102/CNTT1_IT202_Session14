create database ss14_b6;
use ss14_b6;
create table users(
    user_id int primary key auto_increment,
    username varchar(50) not null,
    post_count int default 0,
    friends_count int default 0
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

create table friend_requests(
    request_id int primary key auto_increment,
    from_user_id int not null,
    to_user_id int not null,
    status enum('pending','accepted','rejected') default 'pending',
    foreign key(from_user_id) references users(user_id),
    foreign key(to_user_id) references users(user_id)
);

create table friends(
    user_id int not null,
    friend_id int not null,
    primary key(user_id, friend_id),
    foreign key(user_id) references users(user_id),
    foreign key(friend_id) references users(user_id)
);

delimiter //
create procedure sp_accept_friend_request(
    in p_request_id int,
    in p_to_user_id int
)
begin
    declare v_from_user_id int;
    declare v_status varchar(20);
    set transaction isolation level repeatable read;
    start transaction;
    select from_user_id, status into v_from_user_id, v_status
    from friend_requests
    where request_id = p_request_id and to_user_id = p_to_user_id
    for update;

    if v_from_user_id is null or v_status <> 'pending' then
        rollback;
    else
        if exists(
            select 1 from friends where user_id = p_to_user_id and friend_id = v_from_user_id) then
            rollback;
        else
            insert into friends(user_id, friend_id)
            values(p_to_user_id, v_from_user_id);

            insert into friends(user_id, friend_id)
            values(v_from_user_id, p_to_user_id);

            update users
            set friends_count = friends_count + 1
            where user_id in (p_to_user_id, v_from_user_id);

            update friend_requests
            set status = 'accepted'
            where request_id = p_request_id;
            commit;
        end if;
    end if;
end //
delimiter ;

insert into users(username)
values ('alice'), ('bob'), ('charlie');

insert into friend_requests(from_user_id, to_user_id)
values (1, 2);

call sp_accept_friend_request(1, 2);

select * from friends;
select user_id, friends_count from users;
select * from friend_requests;

call sp_accept_friend_request(1, 3);

select * from friends;
select * from friend_requests;