-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE TABLE xmitype(
	typeid			varchar2(10)	not null,
	serviceid		varchar2(10),
	typename		varchar2(20),
	sendtime		varchar2(10),
	ser_type		varchar2(3),
	constraint fk_m_sertype_ser_type FOREIGN KEY (ser_type)
	REFERENCES m_sertype(ser_type)
) tablespace cmis
storage (initial  50k  next 50k   minextents 1 maxextents 121 pctincrease 0);

ALTER TABLE xmitype ADD(CONSTRAINT pk_xmitype
PRIMARY KEY (typeid) USING INDEX TABLESPACE index1
STORAGE (INITIAL 50K NEXT 100K MINEXTENTS 1
MAXEXTENTS 121 PCTINCREASE 0));

CREATE TABLE xmiuser(
	userid			varchar2(11) not null,
	comid			varchar2(10) ,
	CONSTRAINT fk_m_user_userid FOREIGN KEY (userid)
	REFERENCES m_user(user_id)
) TABLESPACE cmis
STORAGE(initial 50K next 100K minextents 1 maxextents 121 pctincrease 0);

ALTER TABLE xmiuser ADD(CONSTRAINT pk_userid
PRIMARY KEY (userid) USING INDEX TABLESPACE index1
STORAGE (INITIAL 10K NEXT 200K MINEXTENTS 1
MAXEXTENTS 121 PCTINCREASE 0));

CREATE TABLE xmiinfor(
	inforid			varchar2(10) not null,
	inforcontent	varchar2(200) ,
	typeid			varchar2(10),
	intime			date,
	sendflag		char(1),
	CONSTRAINT fk_xmitype_typeid FOREIGN KEY (typeid)
	REFERENCES xmitype(typeid)
) TABLESPACE cmis
STORAGE(initial 50K next 100K minextents 1 maxextents 121 pctincrease 0);

ALTER TABLE xmiinfor ADD(CONSTRAINT pk_inforid
PRIMARY KEY (inforid) USING INDEX TABLESPACE index1
STORAGE (INITIAL 50K NEXT 50K MINEXTENTS 1
MAXEXTENTS 121 PCTINCREASE 0));

CREATE TABLE xmisub(
	subid			varchar2(10) not null,
	userid			varchar2(11) ,
	typeid			varchar2(10),
	ordertime		varchar2(10)
) TABLESPACE cmis
STORAGE(initial 50K next 100K minextents 1 maxextents 121 pctincrease 0);

ALTER TABLE xmisub ADD(CONSTRAINT pk_subid
PRIMARY KEY (subid) USING INDEX TABLESPACE index1
STORAGE (INITIAL 50K NEXT 200K MINEXTENTS 1
MAXEXTENTS 121 PCTINCREASE 0));

CREATE SEQUENCE seq_xmiinfor
    START WITH 1
    MAXVALUE 9999999999
    INCREMENT BY 1
    NOCYCLE
CACHE 2;

CREATE SEQUENCE seq_xmisub
    START WITH 1
    MAXVALUE 9999999999
    INCREMENT BY 1
    NOCYCLE
CACHE 2;