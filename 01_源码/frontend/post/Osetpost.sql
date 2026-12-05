-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
rem *******************************************************************
rem *  Build table postdata for posting BMS data to Paging system
rem *******************************************************************
DROP TABLE POSTDATA
/
 
CREATE TABLE POSTDATA (
 SYSID      CHAR(1) NOT NULL,
 RESPCODE   CHAR(2),
 READFLAG   CHAR(1),
 ACTCODE    CHAR(1),
 POSTTIME   DATE,
 OPERATOR   CHAR(8),
 PAGERID    CHAR(8),
 CONTENT    VARCHAR2(455))
/

INSERT INTO POSTDATA VALUES ('A','00','Y','R','01-JUL-95','801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('A','00','Y','R','01-JUL-95','801234','ALEX','T1');
INSERT INTO POSTDATA VALUES ('A','00','Y','R','01-JUL-95','801234','ALEX','T2');
INSERT INTO POSTDATA VALUES ('A','00','Y','R','01-JUL-95','801234','ALEX','T3');
INSERT INTO POSTDATA VALUES ('A','00','Y','R','01-JUL-95','801234','ALEX','T4');
INSERT INTO POSTDATA VALUES ('A','00','Y','R','01-JUL-95','801234','ALEX','T5');
INSERT INTO POSTDATA VALUES ('A','00','Y','R','01-JUL-95','801234','ALEX','T6');
INSERT INTO POSTDATA VALUES ('A','00','Y','R','01-JUL-95','801234','ALEX','T7');
INSERT INTO POSTDATA VALUES ('A','00','Y','R','01-JUL-95','801234','ALEX','T8');
INSERT INTO POSTDATA VALUES ('A','00','Y','R','01-JUL-95','801234','ALEX','T9');

COMMIT
/

rem *******************************************************************
rem *  Build table postlog for post data log file 
rem *******************************************************************
DROP TABLE postlog
/
 
CREATE TABLE POSTLOG (
 SYSID      CHAR(1) NOT NULL,
 RESPCODE   CHAR(2),
 READFLAG   CHAR(1),
 ACTCODE    CHAR(1),
 POSTTIME   DATE,
 OPERATOR   VARCHAR2(8),
 PAGERID    VARCHAR2(8),
 CONTENT    VARCHAR2(455))



rem *******************************************************************
rem *  Build table tpaging for test pager's paging 
rem *******************************************************************
DROP TABLE tpaging
/
 
CREATE TABLE tpaging (
 SYSID      CHAR(1),
 INTERVAL   NUMBER,
 LASTTIME   CHAR(1),
 START      DATE,
 END        DATE
 MESSAGE    VARCHAR2(8),
 CONTENT    VARCHAR2(455))



/****************************************************************************
*  The function take BMS' data into postdata table by BMS application called.
*  and waiting for interface-task return data to BMS application.
*  Return code value: 0 - success 1-99 error 
*  Return data: v_content      (Reference BMS Interface Specification) 
*****************************************************************************/
CREATE OR REPLACE PROCEDURE post_tran
 ( v_sysid    IN     postdata.sysid%TYPE,
   v_actcode  IN     postdata.actcode%TYPE,
   v_pagerid  IN     postdata.pagerid%TYPE,
   v_operator IN     postdata.operator%TYPE,
   v_content  IN OUT postdata.content%TYPE,
   v_respcode IN OUT postdata.respcode%TYPE)
IS 
   cursor postcur is 
          select rowid from postdata
            where readflag='Y' OR (sysdate-posttime)>0.001;     
    v_rowid rowid;
    v_posttime date;
    v_time     date;
BEGIN
    v_posttime := sysdate;
    v_respcode :='99';
    open postcur;
    fetch postcur into v_rowid;
    if postcur%found then
       update postdata set respcode='  ', readflag='N', actcode=v_actcode,
                           pagerid=v_pagerid, operator=v_operator, 
                           posttime=v_posttime, content=v_content
                       where rowid=v_rowid;
       close postcur;
       commit;
       loop
         select respcode,content into v_respcode, v_content from postdata
            where rowid = v_rowid;
         if NOT v_respcode='  ' then
            update postdata set readflag='Y'
                   where rowid = v_rowid;
            commit;
            exit;
         end if;
         if (sysdate-v_posttime)>0.0003 then
            v_respcode := '88';
            exit;
         end if;
       end loop;
     end if;
END post_tran;   
/
