-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
 SP_STNTYPE
 Created by: Pony  98.01.07
 History:
 97.12.12 this procedure is used by 
          powerbuilder frontend application
          to return the stn_type
 Example: 'C'+'229138' -> '11'
	  'C'+'66999'  -> '11'
	  'C'+'1234'   -> '11'
	  'C'+'421234' -> '11'
 	  'C'+'823333' -> '11'
***********************************************/
CREATE OR REPLACE PROCEDURE sp_stntype(
      as_stnid  	IN  VARCHAR2,
      as_pageno 	IN  VARCHAR2,
      as_stn_type	OUT VARCHAR2
) IS

ls_stn_type	 VARCHAR2(4);
ls_temp	         VARCHAR2(20);
li_respcode	 NUMBER(8);
ls_resptext	 VARCHAR2(100);

BEGIN

sp_stnid(as_stnid, as_pageno, ls_temp, ls_temp, ls_temp, ls_stn_type,
         li_respcode, ls_resptext);

as_stn_type := ls_stn_type;
return;


EXCEPTION
   WHEN OTHERS THEN
     as_stn_type := '11';
     return;
END;
/



