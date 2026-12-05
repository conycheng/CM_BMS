-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
--临时性的，10月1日后可删除
create or replace procedure sp_add_gztq

IS
   cursor c_user is
   select user_no from m_vip;
   
   ls_userno   varchar2(11);
   ln_count    number;

BEGIN
     open c_user;
     loop
     fetch c_user into ls_userno;
     EXIT WHEN c_user%NOTFOUND;
        ln_count:=0;
        select NVL(count(*),0) into ln_count from xmiuser where user_no=ls_userno;
        if ln_count=0 then
           insert into xmiuser(user_no,opendate,city_id,status,user_id)
           values(ls_userno,sysdate,'GZ','A','kevin');
           insert into xmisub(subid,user_no,ser_type)
           values(seq_xmisub.nextval,ls_userno,'TQGZ');
     
           commit;
        else
            select NVL(count(*),0) into ln_count from xmisub where user_no=ls_userno and ser_type='GZTQ';
            if ln_count =0 then
               insert into xmisub(subid,user_no,ser_type)
               values(seq_xmisub.nextval,ls_userno,'TQGZ');

               commit;             
            end if;
        end if;
     end loop;
     close c_user;
  EXCEPTION WHEN OTHERS THEN
     rollback;
     return ;
end sp_add_gztq;
/