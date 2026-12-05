-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE or replace FUNcTION f_get_stn_id(
	ai_instring	IN	VARCHAR2
) RETURN VARCHAR2 is
ls_instr	VARCHAR2(40);
ls_temp		VARCHAR2(40);
ls_tel		VARCHAR2(10);
ls_stnid	VARCHAR2(4);
ls_pageno	VARCHAR2(10);
	CURSOR c_stnid(in_string VARCHAR2) IS
		SELECT STN_ID, TEL_NO FROM STN
		 WHERE INSTR(in_string, LTRIM(RTRIM(TEL_NO))) = 1;
begin
  ls_instr := LTRIM(RTRIM(ai_instring));
  OPEN c_stnid(ls_instr);
  LOOP
  FETCH c_stnid into ls_stnid, ls_tel;
  EXIT WHEN c_stnid%NOTFOUND;
    IF ls_stnid <> '9901' or SUBSTR(ls_instr, 5, 1) = '0'	THEN
      IF ls_stnid = 'A' AND SUBSTRB(ls_instr,5,1) <> '0' AND LENGTH(ls_instr) = 11 THEN
	ls_stnid := 'I';
	ls_pageno := SUBSTR(ls_instr,6,6);
	CLOSE c_stnid;
	RETURN ls_stnid || '.' || ls_pageno;
      ELSE
	ls_pageno := SUBSTRB(ls_instr,LENGTH(ls_tel) + 1,LENGTH(ls_instr));
	CLOSE c_stnid;
	RETURN f_get_new_page_no(ls_stnid, ls_pageno);
      END IF;
    ELSE
      ls_stnid := 'D' || SUBSTRB(ls_instr, 5, 1);
      ls_pageno := SUBSTR(ls_instr, 6, LENGTH(ls_instr));
      CLOSE c_stnid;
      RETURN ls_stnid || '.' || ls_pageno;
    END IF;
  END LOOP;
  CLOSE c_stnid;

  If Substr(ls_instr,1,5) in ('95952','96552') Then
     ls_stnid := 'C';
     ls_pageno := Substr(ls_instr,6);
     Return ls_stnid || '.' ||ls_pageno;
  End If;
  If Substr(ls_instr,1,5) in ('95953','96553') Then
     ls_stnid := 'E';
     ls_pageno := Substr(ls_instr,6);
     Return ls_stnid || '.' ||ls_pageno;
  End If;

  RETURN '0';
EXCEPTION
   WHEN OTHERS THEN
	return '0';
end;
/
