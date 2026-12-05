-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
--函数sf_upper_str()将数字小写转换成大写
--Create by kevin  at 1998.03.06
--Modify by kevin last time at 1998.03.06
--参数 输入数字（1，2。。。），返回（一，二。。。)

CREATE OR REPLACE FUNCTION sf_upper_str
    (v_low_num       IN  VARCHAR2)
    Return  VARCHAR2
IS
  ls_cchar    VARCHAR2(20) :='零一二三四五六七八九';
  ls_cstring  VARCHAR2(100);
  i           NUMBER :=1;
  li_len      NUMBER;

BEGIN
  li_len := Length(v_low_num);

 /* For  i In 1 .. li_len Loop
	ls_cstring := ls_cstring + SubStr(ls_cchar, TO_NUMBER(SubStr(v_low_num,i,1))*2 + 1, 2);  
  End loop;
*/
  loop
     ls_cstring := ls_cstring + SubStr(ls_cchar, substr('12',i,1)*2 + 1, 2); 
    if to_char(i)=to_char(li_len) then
        EXIT;
     else
  --      ls_cstring := ls_cstring + SubStr(ls_cchar, TO_NUMBER(SubStr(v_low_num,i,1))*2 + 1, 2); 
        i := i + 1;
     end if;
  end loop;
  return (ls_cstring);
END;
/
