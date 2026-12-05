create or replace procedure test(resp out varchar2 )
is 
begin
	dbms_lock.sleep(2);
end;
/

