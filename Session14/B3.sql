create database ss14_b3;
use ss14_b3;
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

create table followers(
    follower_id int,
    followed_id int,
    primary key (follower_id, followed_id)
);
alter table followers
modify follower_id int not null,
modify followed_id int not null;

alter table followers
add constraint fk_followers_follower foreign key (follower_id) references users(user_id);

alter table followers
add constraint fk_followers_followed foreign key (followed_id) references users(user_id);

create table follow_log (
    log_id int auto_increment primary key,
    follower_id int,
    followed_id int,
    error_message varchar(255),
    created_at datetime default current_timestamp
);
delimiter //
create procedure sp_follow_user(
    in p_follower_id int,
    in p_followed_id int
)
begin
    declare v_count int;
    start transaction;
    if p_follower_id = p_followed_id then
        rollback;
    else
        select count(*) into v_count
        from users
        where user_id = p_follower_id;
        if v_count = 0 then
        rollback;
        else
            select count(*) into v_count
            from users
            where user_id = p_followed_id;
            if v_count = 0 then
            rollback;
            else
                select count(*) into v_count
                from followers
                where follower_id = p_follower_id and followed_id = p_followed_id;
                if v_count > 0 then
                rollback;
                else
                    insert into followers(follower_id, followed_id)
                    values (p_follower_id, p_followed_id);
                    update users
                    set following_count = following_count + 1
                    where user_id = p_follower_id;
                    update users
                    set followers_count = followers_count + 1
                    where user_id = p_followed_id;
                    commit;
                end if;
            end if;
        end if;
    end if;
end //
delimiter ;

