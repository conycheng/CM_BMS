-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************************************
rem *  Build table postdata for posting BMS data to Paging system
rem *******************************************************************/
DROP TABLE SCAN_STRATUS;
/
commit;
 
CREATE TABLE SCAN_STRATUS (
 SYSID      VARCHAR2(1) NOT NULL,
 STATION    VARCHAR2(4),
 START_NO   VARCHAR2(6),
 END_NO     VARCHAR2(6),
 WEEK_DAY   VARCHAR2(1),
 flag       VARCHAR2(1),
 LAST_DATE  DATE   )
/
commit;

INSERT INTO SCAN_STRATUS VALUES ('D','A20 ','0001','0100','3','Y',SYSDATE);
INSERT INTO SCAN_STRATUS VALUES ('D','A21 ','0001','0100','1','Y',SYSDATE);
INSERT INTO SCAN_STRATUS VALUES ('D','A22 ','0001','0100','1','Y',SYSDATE);
COMMIT;



/****************************************************************************
*  The function put BMS' data into postdata table by BMS application called.
*  and waiting for interface-task return data to BMS application.
*  Return code value: 0 - success 1-99 error 
*  Return data: v_content      (Reference BMS Interface Specification) 
*****************************************************************************/

CREATE OR REPLACE PROCEDURE SCAN_PROC
 ( v_rtn OUT NUMBER)
IS
   cursor scancur (v1 varchar2) is 
          select sysid, station, start_no, end_no from scan_stratus
            where (week_day=v1 or week_day='0') and flag = 'Y' ;
    v_sysid      scan_stratus.sysid%TYPE;
    v_station    scan_stratus.station%TYPE;
    v_start_no   scan_stratus.start_no%TYPE;
    v_end_no     scan_stratus.end_no%TYPE;
    v_week       varchar2(1);
    v_resp       varchar2(2);
    v_cont       varchar2(500);
    m_rtn        number(2):= 0;
BEGIN
  v_week := to_char(sysdate-1, 'D');
  open scancur (v_week);
  loop 
     fetch scancur into v_sysid, v_station, v_start_no,v_end_no;
     if scancur%found then
      post_tran(v_sysid, 'N', v_station || v_end_no, 'SCAN',v_start_no, '-2',v_cont,v_resp);    
      m_rtn := m_rtn + 1;
     else
        exit;
     end if;
  end loop;
  v_rtn := m_rtn;
END scan_proc;   
/

