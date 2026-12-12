-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
drop table roam_plan;
create table roam_plan (
  roam_plan varchar2(4) not null,
  channels  varchar2(256) not null,
  descript  varchar2(20) not null);
insert into roam_plan values('01','8512', 'huadong');
rem insert into roam_plan values('01','945294869432',    '东北');
insert into roam_plan values('02','94529486',        '华北');
insert into roam_plan values('03','945294869412',    '华南');
insert into roam_plan values('04','[REDACTED_ACCOUNT]','华东');
commit;

