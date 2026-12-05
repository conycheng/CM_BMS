-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/*该过程检查代理SLT的用户帐号是否重复
* name  sp_check_user_account
* create by kevin 98.9.7
* modify by kevin 98.9.12
* 检查帐号头两字符和长度 */

CREATE OR REPLACE PROCEDURE sp_check_user_account
(v_user_account    IN  VARCHAR2,
 v_flag            OUT NUMBER,
 v_desc            OUT VARCHAR2)

IS
  ls_user_account   VARCHAR2(16);
  ls_acc            VARCHAR2(4);
  ls_desc           VARCHAR2(100);

BEGIN
  ls_desc :='Select descript Into ls_acc From dms_data_dict fail';
  Select descript Into ls_acc From dms_data_dict Where type='DMS_ACC' and code='01';
  If SubStrb(v_user_account,1,2) <> ls_acc Then
     ls_desc :='帐号的头两位应该是：'||ls_acc;
     v_desc :=ls_desc;
     v_flag :=-1;
  ElsIf (Length(v_user_account)>3) AND  (Length(v_user_account)<9) Then
    ls_desc :='SELECT NVL(user_account,'') INTO ls_user_account FROM DMS_CUST fail';
    SELECT NVL(user_account,'') INTO ls_user_account FROM DMS_CUST
      WHERE USER_ACCOUNT=v_user_account;
    IF (length(ls_user_account)>1) OR (ls_user_account <>'') THEN
       ls_desc :='该帐号已经存在';
       v_desc :=ls_desc;
       v_flag :=-1;
    ELSE
       v_flag :=0;
    END IF;
  Else
     ls_desc :='帐号的长度应该是：4--8位';
     v_desc :=ls_desc;
     v_flag :=-1;
  End if;
EXCEPTION WHEN OTHERS THEN
     v_desc :=ls_desc||SQLERRM;
     v_flag :=0;
END;
/