create or replace procedure sp_due_sendflag
is 
begin
       update xmiinfor set sendflag='1' where sendflag='0';
       commit;
end;
/