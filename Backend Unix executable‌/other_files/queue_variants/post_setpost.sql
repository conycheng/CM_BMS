-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************************************
rem *  Build table postdata for posting BMS data to Paging system
rem *******************************************************************/
DROP TABLE POSTDATA;
/
commit;
 
CREATE TABLE POSTDATA (
 SYSID      VARCHAR2(1) NOT NULL,
 RESPCODE   VARCHAR2(2),
 READFLAG   VARCHAR2(1),
 ACTCODE    VARCHAR2(1),
 POSTTIME   DATE,
 OPERATOR   VARCHAR2(8),
 PAGERID    VARCHAR2(10),
 CONTENT    VARCHAR2(600));
/
commit;

/*  *******************************************************************
rem *  Build table postout for post data time-out data 
rem *******************************************************************/
DROP TABLE postout
/
 
CREATE TABLE POSTOUT (
 SYSID      VARCHAR2(1) NOT NULL,
 RESPCODE   VARCHAR2(2),
 READFLAG   VARCHAR2(1),
 ACTCODE    VARCHAR2(1),
 POSTTIME   DATE,
 OPERATOR   VARCHAR2(8),
 PAGERID    VARCHAR2(10),
 CONTENT    VARCHAR2(500))
/
commit;


INSERT INTO POSTDATA VALUES ('A','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('A','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('A','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('A','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('A','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('A','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('A','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('A','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('A','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('A','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('A','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('A','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('A','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('A','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('A','00','Y','R',SYSDATE,'801234','ALEX','T0');


INSERT INTO POSTDATA VALUES ('B','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('B','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('B','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('B','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('B','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('B','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('B','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('B','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('B','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('B','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('B','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('B','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('B','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('B','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('B','00','Y','R',SYSDATE,'801234','ALEX','T0');


INSERT INTO POSTDATA VALUES ('C','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('C','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('C','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('C','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('C','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('C','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('C','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('C','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('C','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('C','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('C','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('C','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('C','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('C','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('C','00','Y','R',SYSDATE,'801234','ALEX','T0');

INSERT INTO POSTDATA VALUES ('D','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('D','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('D','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('D','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('D','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('D','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('D','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('D','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('D','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('D','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('D','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('D','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('D','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('D','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('D','00','Y','R',SYSDATE,'801234','ALEX','T0');
/

COMMIT;



/****************************************************************************
*  The function put BMS' data into postdata table by BMS application called.
*  and waiting for interface-task return data to BMS application.
*  Return code value: 0 - success 1-99 error 
*  Return data: v_content      (Reference BMS Interface Specification) 
*****************************************************************************/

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
   cursor postcur (v1 varchar2) is 
          select rowid from postdata
            where sysid=v1 and (readflag='Y' OR (sysdate-posttime)>0.01)
            order by respcode;     
    v_rowid rowid;
    v_rtn   postdata.respcode%TYPE:='00';
    v_posttime date;
    v_time     date;
BEGIN
  if (v_sysid is null or v_content is null or v_actcode is null or v_pagerid is null or v_operator is null)  then
     v_resp_out := '-1';
  else
    v_posttime := sysdate;
    v_resp_out :='00';
    open postcur (v_sysid);
    loop 
     if v_respcode = '-2' or (v_respcode='-1' and mod(to_number(to_char(v_posttime, 'SS')),5)<4) then
          v_rtn := '-3';
          exit;
     end if;   
     fetch postcur into v_rowid;
     if postcur%notfound then
       close postcur;
       open postcur (v_sysid);    
       if (sysdate-v_posttime)>0.0003 OR v_respcode = '-1' then
          v_rtn := '-3';
          v_resp_out := '-3';
          exit;
       end if;
     else
       close postcur;
       exit;
     end if;
     dbms_lock.sleep(1);
    end loop;
    if v_rtn <> '-3' then
       if v_respcode = '-1' then
         update postdata 
          set sysid=v_sysid, respcode='-1', readflag='N', actcode=v_actcode,
              pagerid=v_pagerid, operator=v_operator,
              posttime=v_posttime, content=v_content
          where rowid=v_rowid;
       else
        update postdata 
          set sysid=v_sysid, respcode='  ', readflag='N', actcode=v_actcode,
              pagerid=v_pagerid, operator=v_operator,
              posttime=v_posttime, content=v_content
          where rowid=v_rowid;
       end if;
       commit;
       if v_respcode <> '-1' then
        loop
         dbms_lock.sleep(1);
         select respcode,content into v_rtn, v_cont_out
 from postdata
            where rowid = v_rowid;
         if NOT v_rtn = '  ' then
            update postdata set readflag='Y'
                   where rowid = v_rowid;
            commit;
            v_resp_out := v_rtn;
            exit;
         end if;
         if (sysdate-v_posttime)>0.0005 then
            v_rtn := '-3';
            exit;
         end if;
       end loop;
/*    else
         dbms_lock.sleep(1);     */
      end if;
     end if; /*  No Time_out */
     if v_rtn='-3' and v_actcode<>'R' then /* The time-out case make copy to postout */
       insert into postout
       values(v_sysid,'-1','N',v_actcode,SYSDATE,v_operator,v_pagerid,v_content);
       commit;
       if (mod(to_number(to_char(v_posttime, 'SS')),5)<4 or v_sysid='A') then
          dbms_lock.sleep(1);       
       end if;
     end if;
   end if; /* No null value  */
END post_tran;   
/
@sp_postp
@sp_postd
@sp_async
/
