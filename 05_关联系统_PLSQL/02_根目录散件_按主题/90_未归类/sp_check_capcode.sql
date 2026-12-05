-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE PROCEDURE sp_check_capcode
IS
  ls_desc   varchar2(100);
BEGIN
   ls_desc :='update freq_capcode set status=E fail';
   UPDATE FREQ_CAPCODE SET STATUS = 'E'
   WHERE 	( FREQ, CAPCODE ) IN
		(SELECT FREQ, CAPCODE FROM PAGER P, FREQ_CAPCODE F
		 WHERE ((P.FREQ1 = F.FREQ AND P.CAPCODE1 = F.CAPCODE) OR
                  (LTRIM(SUBSTR(P.SERIAL_NO,1,5))=F.FREQ AND 
                   RTRIM(SUBSTR(P.SERIAL_NO,6,9))=F.CAPCODE)) AND 
			F.STATUS = 'A');
  COMMIT;
  insert into debug values(sysdate,'check capcode success');
  commit;
EXCEPTION WHEN OTHERS THEN
  ROLLBACK;
  insert into debug values(sysdate,'check capcode fail'||ls_desc);
  commit;
END;
/
