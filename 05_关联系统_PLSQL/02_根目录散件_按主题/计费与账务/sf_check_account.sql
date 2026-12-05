-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/*该过程检查代理SLT的用户帐号是否重复
* name  sp_check_user_account
* create by kevin 98.9.7
* modify by kevin 98.9.7  */

CREATE OR REPLACE PROCEDURE sp_check_user_account
(v_user_account    IN  VARCHAR2,
 v_flag            OUT NUMBER)

IS
  ls_user_account   VARCHAR2(16);
BEGIN
  SELECT NVL(user_account,'') INTO ls_user_account FROM DMS_CUST
      WHERE USER_ACCOUNT=v_user_account;
  IF (length(ls_user_account)>1) OR (ls_user_account <>'') THEN
     v_flag :=-1;
  ELSE
     v_flag :=0;
  END IF;
EXCEPTION WHEN OTHERS THEN
     v_flag :=0;
END;
/