-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
rem *******************************************************************
rem *  Build table postdata for posting BMS data to Paging system
rem *******************************************************************
DROP TABLE POSTDATA;
/
 
CREATE TABLE POSTDATA (
 SYSID      VARCHAR2(1) NOT NULL,
 RESPCODE   VARCHAR2(2),
 READFLAG   VARCHAR2(1),
 ACTCODE    VARCHAR2(1),
 POSTTIME   DATE,
 OPERATOR   VARCHAR2(8),
 PAGERID    VARCHAR2(10),
 CONTENT    VARCHAR2(500));
/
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
INSERT INTO POSTDATA VALUES ('A','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('A','00','Y','R',SYSDATE,'801234','ALEX','T0');
INSERT INTO POSTDATA VALUES ('A','00','Y','R',SYSDATE,'801234','ALEX','T0');
/

COMMIT;
/

/***********

rem *******************************************************************
rem *  Build table postlog for post data log file 
rem *******************************************************************
/
COMMIT;
/

/***********

rem *******************************************************************
rem *  Build table postlog for post data log file 
rem *******************************************************************
/
COMMIT;
/

/***********

rem *******************************************************************
rem *  Build table postlog for post data log file 
rem *******************************************************************
/
COMMIT;
/

/***********

rem *******************************************************************
rem *  Build table postlog for post data log file 
rem *******************************************************************
/
COMMIT;
/

/***********

rem *******************************************************************
rem *  Build table postlog for post data log file 
rem *******************************************************************
/
COMMIT;
/

/***********

rem *******************************************************************
rem *  Build table postlog for post data log file 
rem *******************************************************************
DROP TABLE postlog
/
 
CREATE TABLE POSTLOG (
 SYSID      VARCHAR2(1) NOT NULL,
 RESPCODE   VARCHAR2(2),
 READFLAG   VARCHAR2(1),
 ACTCODE    VARCHAR2(1),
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
 SYSID      VARCHAR2(1),
 INTERVAL   NUMBER,
 LASTTIME   VARCHAR2(1),
 START      DATE,
 END        DATE
 MESSAGE    VARCHAR2(8),
 CONTENT    VARCHAR2(455))

**************/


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
   v_content  IN     postdata.content%TYPE,
   v_respcode IN     postdata.respcode%TYPE,
   v_cont_out OUT    postdata.content%TYPE,
   v_resp_out OUT    postdata.respcode%TYPE)
IS
   cursor postcur is 
          select rowid from postdata
            where readflag='Y' OR (sysdate-posttime)>0.001;     
    v_rowid rowid;
    v_rtn   postdata.respcode%TYPE;
    v_posttime date;
    v_time     date;
BEGIN
    v_posttime := sysdate;
    v_resp_out :='99';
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
         if (sysdate-v_posttime)>0.0002 then
            v_resp_out := '88';
            exit;
         end if;
       end loop;
     end if;
END post_tran;   
/
