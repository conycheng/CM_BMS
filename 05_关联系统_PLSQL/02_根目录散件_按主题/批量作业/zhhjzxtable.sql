-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create table sms_transmit
(
user_id		varchar2(20) not null,
recvdate	date default sysdate,
dealdate	date,
calling 	varchar2(14),
gsm_no		varchar2(11) not null,
msg		varchar2(500) not null,
flag		varchar2(1) default 'N' check (flag in('N','Y')),
foreign key(user_id) references bms_user(user_id)
);


create table bms_user
(
user_id		varchar2(20) primary key,
user_level	varchar2(2) not null,
user_group	varchar2(4) not null,
status		varchar2(1) default 'A' check (status in ('A','S')) not null,
flag		varchar2(1),
tran_site	varchar2(4),
pw_modi_date	date,
user_name	varchar2(20),
memo		varchar2(40),
read_flag	varchar2(1)
);

create table sms_cust
(
gsm_no 		varchar2(11) primary key,
status 		varchar2(1) not null check (status in ('A','S')),
password	varchar2(10) not null,
mobile_type	varchar2(1),
call_word	varchar2(100) default 'Hello,unicom secretary station',
reply_word	varchar2(100),
open_date	date
);

create table sms_remind
(
user_id		varchar2(20) not null,
gsm_no		varchar2(11) not null,
remind_time	date not null,
msg		varchar2(500) not null,
flag		varchar2(1) default 'N' check( flag in ('N','Y','E')),
foreign key(user_id) references bms_user(user_id),
foreign key(gsm_no) references sms_cust(gsm_no)
);

create table sms_sendlog
(
user_id		varchar2(20) not null,
systemdate	date default sysdate,
calling 	varchar2(14),
gsm_no		varchar2(11) not null,
msg		varchar2(500) not null,
flag		varchar2(1) default 'N' check (flag in('N','Y')),
foreign key(user_id) references bms_user(user_id)
);
