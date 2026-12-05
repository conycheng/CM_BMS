-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
drop index PK_POSTDATA1
/

drop table POSTDATA cascade constraints
/

-- ============================================================
--   Table: POSTDATA                                           
-- ============================================================
create table POSTDATA
(
    SYSID     VARCHAR2(1)            default 'A' not null,
    RESPCODE  VARCHAR2(2)            null    ,
    READFLAG  VARCHAR2(1)            null    ,
    ACTCODE   VARCHAR2(1)            not null,
    POSTTIME  DATE                   null    ,
    OPERATOR  VARCHAR2(8)            null    ,
    PAGERID   VARCHAR2(10)           not null,
    CONTENT   VARCHAR2(600)          null    ,
    MSG_ID    VARCHAR2(4)            default ' ' not null,
    constraint PK_POSTDATA1 primary key (ACTCODE, PAGERID,SYSID, MSG_ID)
)
/

CREATE OR REPLACE PROCEDURE post_tran
 ( v_sysid    IN     postdata.sysid%TYPE,
   v_actcode  IN     postdata.actcode%TYPE,
   v_pagerid  IN     postdata.pagerid%TYPE,
   v_operator IN     postdata.operator%TYPE,
   v_content  IN     postdata.content%TYPE,
   v_respcode IN     postdata.respcode%TYPE,
   v_cont_out OUT    postdata.content%TYPE,
   v_resp_out OUT    postdata.respcode%TYPE)
IS
   cursor postche(v1 varchar2, v2 varchar2) is
          select rowid from postdata
            where actcode=v1 and pagerid=v2;
   cursor postcur is
          select rowid from postdata
            where readflag='Y' OR ((sysdate-posttime)>0.005 and respcode NOT IN ('S','  '));
    v_rowid    rowid;
    v_rtn      postdata.respcode%TYPE:='00';
    v_int      number(8,6);
    v_posttime date;
    v_wait     postdata.operator%TYPE;
    v_resp     varchar2(2):='  ';
BEGIN
  if (v_sysid is null or v_content is null or v_actcode is null or v_pagerid is null or v_operator is null)  then
     v_resp_out := '-1';
     return;
  end if;
  if v_respcode='-1' then
     v_wait := substr(v_operator,1,1) || '%';
  else
     v_wait := v_operator;
  end if;
  v_posttime := sysdate;
  v_resp_out :='00';
  open postche(v_actcode, v_pagerid);
  fetch postche into v_rowid;
  if postche%notfound then
     close postche;
     open postcur;
     fetch postcur into v_rowid;
     if postcur%notfound then
        close postcur;
        insert into postdata
        values(v_sysid,v_resp,'N',v_actcode,v_posttime,v_wait,v_pagerid,v_content,' ');
        commit;
        select rowid, v_posttime-posttime into v_rowid,v_int from postdata
         where pagerid=v_pagerid and actcode=v_actcode;
     else
        close postcur;
        update postdata
        set sysid=v_sysid, respcode=v_resp, readflag='N', actcode=v_actcode,
             pagerid=v_pagerid, operator=v_wait,
             posttime=v_posttime, content=v_content
         where rowid=v_rowid;
        commit;
     end if;
  else
     close postche;
     update postdata
        set sysid=v_sysid, respcode=v_resp, readflag='N', actcode=v_actcode,
             pagerid=v_pagerid, operator=v_wait,
             posttime=v_posttime, content=v_content
         where rowid=v_rowid;
        commit;
  end if;
  if substr(v_wait,2,1) <> '%' then
   loop
      dbms_lock.sleep(1);
      select respcode,substrb(content,1,538) into v_rtn, v_cont_out
            from postdata
            where rowid = v_rowid;
      if v_rtn <> '  ' AND v_rtn <> 'S' then
         update postdata set readflag='Y'
                where rowid = v_rowid;
         commit;
         v_resp_out := v_rtn;
         return;
      end if;
      if (sysdate-v_posttime)>0.0004 then
         if v_actcode IN ('W','M') then
            v_resp_out := '00';
         else
            v_resp_out := '-3';
         end if;
         exit;
      end if;
   end loop;
  else
   dbms_lock.sleep(1);
  end if;
  return;
exception
  when others then
       v_resp_out := '-4';
       return;
END post_tran;
/
@sp_postp
@sp_postd
@sp_async
