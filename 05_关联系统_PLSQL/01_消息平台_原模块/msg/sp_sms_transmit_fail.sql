-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_sms_transmit_fail
(
	as_instring IN VARCHAR2,
	as_resptext OUT VARCHAR2
) IS

ls_type         	VARCHAR2(2);
ls_gsmno                VARCHAR2(11);
ls_flag         	VARCHAR2(1) :='~';


BEGIN
	ls_type  :=RTRIM(LTRIM(SUBSTRB(as_instring,4,2)));
        ls_gsmno :=RTRIM(LTRIM(SUBSTRB(as_instring,6,11)));
	if ls_type='AU' then   --new customer
          begin
           Insert into sms_transmit values(ls_gsmno,ls_type,as_instring,sysdate,'N');
           commit;
           as_resptext := '2Open Succeedfully!~0';
           Return;
          exception WHEN OTHERS THEN
           Rollback;
           as_resptext := '1Open Fail!~1';
           Return;

          end;
	elsif ls_type='MU' then  --modify cust info
	  begin
           Insert into sms_transmit values(ls_gsmno,ls_type,as_instring,sysdate,'N');
           commit;
           as_resptext := '2Update Succeedfully!~0';
           Return;
          exception WHEN OTHERS THEN
           Rollback;
           as_resptext := '1Update Fail!~1';
           Return;

          end;
	elsif ls_type='DU' then --delete cust
	  begin
           Insert into sms_transmit values(ls_gsmno,ls_type,as_instring,sysdate,'N');
           commit;
           as_resptext := '2Delete Succeedfully!~0';
           Return;
          exception WHEN OTHERS THEN
           Rollback;
           as_resptext := '1Delete Fail!~1';
           Return;

          end;
        else
           as_resptext := '1Data Error!~0';
           Return;
        end if;
exception when OTHERS THEN
  ROLLBACK;

   as_resptext := '1Exception Error!';

END;
/