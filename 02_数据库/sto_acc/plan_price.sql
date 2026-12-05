-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_add_acc_model(
respcode OUT number,
resptext OUT varchar2,
temp     OUT varchar2
) IS

ls_model_code varchar2(15);
ls_descript   varchar2(50);
ln_price      number(7,2);
ls_debug      varchar2(100);

cursor c_acc_model is
select model_code from model where model_type = 'B' minus select model_code from plan_price where model_type='A';

begin
  ls_debug := 'Open error!';
  open c_acc_model;
  loop
    ls_debug := 'fetch False!';
    fetch c_acc_model into ls_model_code;
      EXIT WHEN c_acc_model%NOTFOUND;

    ls_debug := 'select error';
    begin
       select descript into ls_descript from model
       where model_code = ls_model_code;
    exception when others then
       ln_price := 0;
    end ;
    
    ls_debug := 'Insert False!';
    insert into plan_price values
    (ls_model_code,'A','N',ls_descript,0,null,'R','ZXM',sysdate);

    commit;
  end loop;
  close c_acc_model;
  
  respcode := 0;
  resptext := 'OK';
exception when others then
  temp := '400';
  Rollback;
  respcode := SQLCODE;
  resptext := ls_debug;
end;
/