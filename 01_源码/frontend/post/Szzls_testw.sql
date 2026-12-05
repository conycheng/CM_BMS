set serveroutput on 
set verify OFF
variable respcode number;
variable resptext varchar2(600);
exec sp_szzls_post_write('H','999133','BMS',:respcode, :resptext);
print resptext;
print respcode;
