
set serveroutput on;
set VERIFY off;
variable resp number;
variable text varchar2(500);
exec sp_cmnet_update_subfee('000036','600','19990928','CMB',:resp,:text);
print resp;
print text;
