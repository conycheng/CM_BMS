-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
drop table work_sheet
go
CREATE TABLE work_sheet (
	id      VARCHAR(2)	NOT NULL,	
	item	VARCHAR(40)	NOT NULL,
	target		VARCHAR(40)	null,
	months		varchar(10)		null,
	finish_date     varchar(10)	null,
	resp_dep	varchar(20)	null,
	resp_opr	varchar(20) null,
	finished_date	varchar(10)  null,
        leader          varchar(10)  null,
        confirm_opr     varchar(10)  null,
        memo            text	null
)

CREATE TABLE work_diary(
       opr      varchar(10)  not null,
       rep_opr  varchar(10)  null,
       wdate    varchar(10)  not null,
       qtype    varchar(20)  not null,
       qfrom    varchar(20)  not null,
       memo     text  null
)
CREATE TABLE work_exam(
       months      varchar(10)  not null,
       opr  varchar(10)  null,
       quantify    varchar(2)  not null,
       difficulty    varchar(10)  not null,
       attitude    varchar(20)  not null,
       finish_plan varchar(10) null,
       heart       varchar(20) null,
       complain    varchar2(2) null,
       memo     text  null
)
CREATE TABLE work_sheet (
	id      VARCHAR(2)	NOT NULL,	
	item	VARCHAR(40)	NOT NULL,
	target		VARCHAR(40)	null,
	months		varchar(10)		null,
	finish_date     varchar(10)	null,
	resp_dep	varchar(20)	null,
	resp_opr	varchar(20) null,
	finished_date	varchar(10)  null,
        leader          varchar(10)  null,
        confirm_opr     varchar(10)  null,
        memo            text	null
)

CREATE TABLE work_diary(
       opr      varchar(10)  not null,
       rep_opr  varchar(10)  null,
       wdate    varchar(10)  not null,
       qtype    varchar(20)  not null,
       qfrom    varchar(20)  not null,
       memo     text  null
)
CREATE TABLE work_exam(
       months      varchar(10)  not null,
       opr  varchar(10)  null,
       quantify    varchar(2)  not null,
       difficulty    varchar(10)  not null,
       attitude    varchar(20)  not null,
       finish_plan varchar(10) null,
       heart       varchar(20) null,
       complain    varchar2(2) null,
       memo     text  null
)
CREATE TABLE comate(
       english_name      varchar(10)  not null,
       chinese_name  varchar(10)  not null,
       tel_no    varchar(10)   null,
       pageing    varchar(10)   null,
       email    varchar(20)   null
 
)

CREATE TABLE work_sheet (
	id      VARCHAR(2)	NOT NULL,	
	item	VARCHAR(40)	NOT NULL,
	target		VARCHAR(40)	null,
	months		varchar(10)		null,
	finish_date     varchar(10)	null,
	resp_dep	varchar(20)	null,
	resp_opr	varchar(20) null,
	finished_date	varchar(10)  null,
        leader          varchar(10)  null,
        confirm_opr     varchar(10)  null,
        memo            text	null
)

CREATE TABLE work_diary(
       opr      varchar(10)  not null,
       rep_opr  varchar(10)  null,
       wdate    varchar(10)  not null,
       qtype    varchar(20)  not null,
       qfrom    varchar(20)  not null,
       memo     text  null
)
CREATE TABLE work_exam(
       months      varchar(10)  not null,
       opr  varchar(10)  null,
       quantify    varchar(2)  not null,
       difficulty    varchar(10)  not null,
       attitude    varchar(20)  not null,
       finish_plan varchar(10) null,
       heart       varchar(20) null,
       complain    varchar2(2) null,
       memo     text  null
)
CREATE TABLE on_user(
       user_id      varchar(10)  not null,
       user_name  varchar(10)   null,
       password    varchar(10)   not null,
       limit    varchar(10)   null,
       status    varchar(20)   null
 
)