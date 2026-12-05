set serveroutput on;
set VERIFY off;
variable text varchar2(500);
exec sp_paging_sub_fee('88000505     239213005            MC   1393026616                       10PA0000164778430404751008103                     19990723            495968                                                                                                                                                                 ',:text);
print text;
