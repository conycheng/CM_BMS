-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE trigger tr_m_cminfo_afterstatement
 AFTER INSERT  ON m_cminfo
DECLARE
     this_userno         varchar2(11);
         
 BEGIN

	-----取得user_no的相关参数
	this_userno := :new.user_no;

      IF substr(this_userno,1,7) not in ('1390302','1380229','1380989','1380986','1380988','1390243') THEN
         
         raise_application_error(-20008, '手机号码不是深圳的');
         RETURN;
      END IF;
 
  --EXCEPTION WHEN OTHERS THEN
     --raise_application_error(-20007, 'error happen!');
     --RETURN;
END tr_m_cminfo_afterstatement;
