-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_test_c
is 

t_num number(3);
t_id number(6);
t_num_char varchar2(8);

begin
  t_num := 1;
  t_id := 20001;
  loop
    if t_num > 99 then
      exit;
    end if;  
    t_num_char := '123456'||lpad(to_char(t_num),2,'0');      
    insert into mlogic_temp_random_bak values(to_char(t_id),t_num_char,null);
    t_num := t_num + 1;
    t_id := t_id + 1;    
  end loop;
  commit;
 
end;
/

