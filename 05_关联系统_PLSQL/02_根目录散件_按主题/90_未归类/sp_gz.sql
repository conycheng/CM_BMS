-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_gz_num
is 
 ln_num       number(6);
 i            number(2);
 j            number(2);
 ls_err_desc  varchar2(100);
 ls_str1       varchar2(10);
 ls_str2       varchar2(10);

begin
  while i<=9  loop
      ls_str1 :=to_char(i)||'%';
      ls_err_desc :='select count(*) from page_num fail '||ls_str1;
      select nvl(count(*),0) into ln_num from page_num where stn_id='E' and status='E' 
        and page_no like ls_str1;    
      ls_err_desc :='insert into v_temp fail '||ls_str1;
      insert into v_temp values('E'||ls_str1,ln_num);
      ln_num :=0;
      for j in 0 .. 9 loop
          ls_str2 :=to_char(i)||to_char(j)||'%';
          ls_err_desc :='select count(*) from page_num fail '||ls_str2;
          select nvl(count(*),0) into ln_num from page_num where stn_id='E' and status='E' 
            and page_no like ls_str2; 
          if ln_num<=100 then   
             ls_err_desc :='insert into v_temp fail '||ls_str2;
             insert into v_temp values('E'||ls_str2,ln_num);
             ln_num :=0;
          end if;
      end loop;
      i :=2*i + 1;
  end loop;
  commit;
exception when others then
   rollback;
   insert into debug values(sysdate,ls_err_desc);
   commit;
end;
/