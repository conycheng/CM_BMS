
set serveroutput on;
declare
  ls_text varchar2(3) ;
begin
  bms.sp_rpc('B0295953408668    1234  ',ls_text);
  dbms_output.put_line('return data:'||ls_text);
end;
/
