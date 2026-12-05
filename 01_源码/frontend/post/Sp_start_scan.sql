-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.

DROP TABLE scan_schedule;
CREATE TABLE scan_schedule(
   scan_order		NUMBER(5)   NOT NULL
			            CONSTRAINT scan_schedule_uk UNIQUE,
   stn_id		VARCHAR2(4) NOT NULL
                                    CONSTRAINT scan_schedult_fk
				    REFERENCES bms.stn(stn_id),
   start_no		VARCHAR2(7) NOT NULL,
   end_no		VARCHAR2(7) NOT NULL,
   scanning_no		VARCHAR2(7) NOT NULL,
   success		NUMBER(7),
   fail			NUMBER(7),
   start_time		DATE,
   end_time		DATE
);
      
/********************************************************
 Function: Read scan_schedule table and start sp_scan()
           sp_start_scan()
                  |
                   -> sp_scan()
                      |
                       ->sp_check()
 Authour: Jonson Huo
 Created: Jan-19-1999
 History:
**********************************************************/
CREATE OR REPLACE PROCEDURE sp_start_scan(
      ai_respcode   OUT NUMBER,
      as_resptext   OUT VARCHAR2
) IS
v_scanorder     scan_schedule.scan_order%TYPE;
v_stnid		scan_schedule.stn_id%TYPE;
v_startno	scan_schedule.start_no%TYPE;
v_endno		scan_schedule.end_no%TYPE;
v_scanningno    scan_schedule.scanning_no%TYPE;
v_success	NUMBER(5);
v_fail		NUMBER(5);
v_respcode	NUMBER(5);
v_resptext	VARCHAR2(100); 

CURSOR c_schedule IS 
	SELECT scan_order,stn_id,start_no,end_no,scanning_no,success,fail
           FROM scan_schedule
		WHERE scanning_no < end_no OR
		      scanning_no IS NULL OR
		      scanning_no = ''
			ORDER BY scan_order;
BEGIN
 OPEN c_schedule;
 LOOP
  FETCH c_schedule INTO v_scanorder,v_stnid,v_startno,v_endno,v_scanningno,
			v_success,v_fail;
  EXIT WHEN c_schedule%NOTFOUND;
  IF v_success IS NULL OR v_success = '' THEN
	UPDATE scan_schedule SET success = 0
          WHERE scan_order = v_scanorder;
 	COMMIT;
  END IF;
  IF v_fail IS NULL OR v_fail = '' THEN
	UPDATE scan_schedule SET fail = 0
	  WHERE scan_order = v_scanorder;
	COMMIT;
  END IF;

  IF to_number(v_scanningno) < to_number(v_startno) OR
     to_number(v_scanningno) > to_number(v_endno) THEN
       ai_respcode :=-1;
       as_resptext := 'scanning_no should between start_no and end_no!!';
       return;
  END IF;

  IF to_number(v_endno)< to_number(v_startno) THEN
       ai_respcode :=-1;
       as_resptext := 'end_no should >= start_no!!';
       return; 
  END IF;
  -- log scan start time
  UPDATE scan_schedule SET start_time = sysdate
	WHERE scan_order = v_scanorder;
  COMMIT;
  -- delete formar check result in scan
  DELETE FROM scan
     WHERE stn_id = v_stnid AND
           page_no >= v_scanningno AND
           page_no <= v_endno;
  COMMIT;
  sp_scan(v_scanorder,v_stnid,v_scanningno,v_endno,v_resptext,v_respcode);
  
  -- log scan end time
  UPDATE scan_schedule SET end_time = sysdate
	WHERE scan_order = v_scanorder;
  COMMIT;
 END LOOP;
 CLOSE c_schedule;
 ai_respcode := v_respcode;
 as_resptext := v_resptext;
 
 EXCEPTION
    WHEN NO_DATA_FOUND THEN
	ROLLBACK;
	ai_respcode := -1;
	as_resptext := 'NO_DATA_FOUND EXCEPTION ARISED';
	return;
    WHEN OTHERS THEN
	ROLLBACK;
	ai_respcode := -1;
	as_resptext := 'OTHERS EXCEPTION ARISED';
END;
/
show errors

