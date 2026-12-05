-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE TABLE smsc_web_report (
	com_name varchar2(20),
	report_date date,
	user_num number(7),
	pager_out number(7),
	new_in number(7),
	user_loss  number(7),
	new_add number(7));
alter table smsc_web_report add (constraint smsc_webreport_pk
  primary key (com_name,report_date) using index tablespace indexes);
