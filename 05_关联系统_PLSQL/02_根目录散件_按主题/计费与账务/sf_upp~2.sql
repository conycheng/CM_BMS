-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE FUNCTION sf_upper_money
    (v_lower_money       NUMBER)
    RETURN   VARCHAR2
IS
   ls_lower_money      VARCHAR2(20);
   ls_upper_money      VARCHAR2(100);
   i                   NUMBER(2);
   l_len               NUMBER(10);
   ls_1                VARCHAR2(4);
   ls_2                VARCHAR2(4);
   ls_3                VARCHAR2(4);
   ls_4                VARCHAR2(1) :='0';
   flag                VARCHAR2(1) :='T';

BEGIN
   ls_lower_money :=LTRIM(TO_CHAR(v_lower_money,'999999999.99'),'');
   l_len :=Length(ls_lower_money);
   For i IN 1..l_len LOOP
       ls_3 :=SUBSTR(ls_lower_money,i,1);

       if ls_3='1' then
 			 if ls_4<>'0'  then
             ls_1 :='“º';
			 else
				ls_1 :='¡„“º';
          end if;
       elsif ls_3='2' then
          if ls_4<>'0'  then
             ls_1 :='∑°';
			 else
				ls_1 :='¡„∑°';
          end if;
       elsif ls_3='3' then
          if ls_4<>'0'  then
             ls_1 :='»˛';
			 else
				ls_1 :='¡„»˛';
          end if;
       elsif ls_3='4' then
		    if ls_4<>'0'  then
          	ls_1 :='À¡';
			 else
				ls_1 :='¡„À¡';
          end if;
       elsif ls_3='5' then
			 if ls_4<>'0' then
          	ls_1 :='ŒÈ';
			 else
				ls_1 :='¡„ŒÈ';
          end if;
      elsif ls_3='6' then
			 if ls_4<>'0' then
          	ls_1 :='¬Ω';
			 else
				ls_1 :='¡„¬Ω';
          end if;
       elsif ls_3='7' then
			 if ls_4<>'0' then
          	ls_1 :='∆‚';
			 else
				ls_1 :='¡„∆‚';
          end if;
       elsif ls_3='8' then
			 if ls_4<>'0' then
          	ls_1 :='∞∆';
			 else
				ls_1 :='¡„∞∆';
          end if;
       elsif ls_3='9' then
			 if ls_4<>'0' then
          	ls_1 :='æ¡';
			 else
				ls_1 :='¡„æ¡';
          end if;
       elsif ls_3='0' then
--          if ls_4<>'0'  then
--             ls_1 :='¡„';
--        end if;
            ls_2 :='';
       elsif ls_3='.' then
          ls_1 :='';
       else
          ls_1 :='';
       end if;

       If ls_3<>'0'  Then
       if l_len-3-i+1=8 then
          ls_2 :='«™';
       elsif l_len-3-i+1=7 then
          ls_2 :='∞€';
       elsif l_len-3-i+1=6 then
          ls_2 :=' ∞';
       elsif l_len-3-i+1=5 then
          ls_2 :='ÕÚ';
       elsif l_len-3-i+1=4 then
          ls_2 :='«™';
       elsif l_len-3-i+1=3 then
          ls_2 :='∞€';
       elsif l_len-3-i+1=2 then
          ls_2 :=' ∞';
       elsif l_len-3-i+1=1 then
          ls_2 :='‘™';
       elsif l_len-3-i+1=0 then
          ls_2 :='';
       elsif l_len-3-i+1=-1 then
          ls_2 :='Ω«';
       elsif l_len-3-i+1=-2 then
          ls_2 :='∑÷';
       else
          ls_2 :='';
       end if;
       End if;
       if ls_1='' then
          if l_len-i+1<>-1 and l_len-3+1<>1 then
             ls_2 :='';
          end if;
          ls_upper_money :=ls_upper_money || ls_1 || ls_2;
       else
          ls_upper_money :=ls_upper_money || ls_1 || ls_2;
       end if;
       ls_4 :=ls_3;
       ls_1 :='';
   End Loop;
   
   RETURN(ls_upper_money);
END;
/
