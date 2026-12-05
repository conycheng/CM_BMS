-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
--internet代理服务银行帐号检查
--kevin 1998.03.19
--modify by kevin 98.10.22
--参数 v_type(对公对私) v_bank_id(银行代码) v_account(银行帐号)

CREATE OR REPLACE PROCEDURE sp_check_account (
    v_type        IN  VARCHAR2,
    v_bank_id     IN  VARCHAR2,
    v_account     IN  VARCHAR2,
    v_as_code     OUT VARCHAR2,        --1:success 0:fail
    v_as_desc     OUT VARCHAR2 )
IS 
  ls_code     VARCHAR2(1);
  ls_desc     VARCHAR2(100);
BEGIN
    if v_type='' or v_bank_id='' then
       ls_code :='0';
       ls_desc := ls_desc||' 用户类别或银行代码没选';
    end if;
    if v_bank_id = '01' or v_bank_id = '13' or v_bank_id = '14' or v_bank_id = '15' then
       ls_code :='1';
    end if;
    if v_type = '2' and v_bank_id = '02' then    --对私
       if length(v_account)<>12 then
          ls_code :='0';
          ls_desc := ls_desc||' 该帐号应该为'||'12 位';
       elsif length(v_account)=12 and substr(v_account,1,1)<>'0' and substr(v_account,1,1)<>'1' and substr(v_account,1,1)<>'7' then
          ls_desc := ls_desc||' 该帐号第1位应该为'||'0，1，7';
          ls_code :='0';
       elsif length(v_account)=12 and (substr(v_account,1,1)='0' or substr(v_account,1,1)='1' or substr(v_account,1,1)='7') then
          ls_code :='1';
       end if;
    elsif v_type = '1' and v_bank_id = '02' then    --对公
       if length(v_account)<>11 then
          ls_code :='0';
          ls_desc := ls_desc||' 该帐号应该为'||'11 位';
       elsif length(v_account)=11 and substr(v_account,1,1)<>'2' then
          ls_desc := ls_desc||' 该帐号第1位应该为'||'2';
          ls_code :='0';
        elsif length(v_account)=11 and substr(v_account,1,1)='2' then
          ls_code :='1';
       end if;
    end if;

    if v_type = '2' and v_bank_id = '03' then    --对私
       if length(v_account)<>18  then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号应该为'||'18 位,';
       elsif  length(v_account)=18 and substr(v_account,1,5)<>'63584' and substr(v_account,10,2)<>'01' then
          ls_code :='0';
          ls_desc := ls_desc||' 该帐号头5位应该为'||'63584'||' 第10,11位应该是01';
       elsif  length(v_account)=18 and substr(v_account,1,5)='63584' and substr(v_account,10,2)='01' then
          ls_code :='1';
       end if;

    elsif v_type = '1' and v_bank_id = '03' then    --对公
       if length(v_account)<>18  then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号应该为'||'18 位,';
       elsif length(v_account)=18 and substr(v_account,1,5)<>'63584' and substr(v_account,10,2)<>'21' then
          ls_code :='0';
          ls_desc := ls_desc||' 该帐号头5位应该为'||'63584';
       elsif length(v_account)=18 and substr(v_account,1,5)='63584' and substr(v_account,10,2)='21' then
          ls_code :='1';
       end if;
    end if;
    if v_type = '2' and v_bank_id = '04' then    --对私
       if length(v_account)<>13  then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号应该为'||'13位,';
       elsif length(v_account)=13 and substr(v_account,5,1)<>'1' then
          ls_code :='0';
          ls_desc := ls_desc||' 该帐号第5位应该为'||'1'||' 第1位应该为0';
       elsif length(v_account)=13 and substr(v_account,5,1)='1'  then
          ls_code :='1';
       end if;
    elsif v_type = '1' and v_bank_id = '04' then    --对公
       if length(v_account)<>13  then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号应该为'||'13 位,';
       elsif length(v_account)=13 and substr(v_account,5,1)<>'0'  then
          ls_code :='0';
          ls_desc := ls_desc||' 该帐号第1,5位应该为'||'0';
       elsif length(v_account)=13 and substr(v_account,5,1)='0' then
          ls_code :='1';
       end if;
    end if;

    if v_type = '2' and v_bank_id = '05' then    --对私
       if length(v_account)<>12 then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号应该为'||'12位,';
       elsif length(v_account)=12 and substr(v_account,4,1)<>'7' then
          ls_code :='0';
          ls_desc := ls_desc||' 该帐号第4位应该为'||'7';
       elsif length(v_account)=12 and substr(v_account,4,1)='7' then
          ls_code :='1';
       end if;
    elsif v_type = '1' and v_bank_id = '05' then    --对公
       --if length(v_account)<>15  then
        --  ls_code :='0';
        --  ls_desc := ls_desc|| ' 该帐号应该为'||'15 位,';
       if length(v_account)=15 and substr(v_account,4,1)<>'0'  then
          ls_code :='0';
          ls_desc := ls_desc||' 该帐号应该为15 位,'||' 该帐号第4位应该为'||'0';
       elsif  length(v_account)=15 and substr(v_account,4,1)='0'  then
          ls_code :='1';
       elsif length(v_account)<15 and substr(v_account,7,3)='507' then
          ls_code :='1';
       end if;
    end if;

    if v_type = '2' and v_bank_id = '06' then    --对私
       if length(v_account)<>12 then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号应该为'||'12位';
       else
          ls_code :='1';
       end if;

    elsif v_type = '1' and v_bank_id = '06' then    --对公
       if length(v_account)<>13  then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号应该为'||'13 位,';
       elsif length(v_account)=13  then
          ls_code :='1';
       end if;
    end if;

    if v_type = '2' and v_bank_id = '07' then    --对私
       if length(v_account)<>18 and length(v_account)<>19 then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号应该为'||'18或19位,';
       elsif length(v_account)=18 and substr(v_account,7,1)<>'1' then
          ls_code :='0';
          ls_desc := ls_desc||' 该帐号应该为18位'||' 该帐号第7位应该为1';
       elsif length(v_account)=19 and substr(v_account,9,1)<>'9' then
          ls_code :='0';
          ls_desc := ls_desc||' 该帐号应该为19位'||' 该帐号第9位应该为9';
       else
          ls_code :='1';
       end if;
    elsif v_type = '1' and v_bank_id = '07' then    --对公
       if length(v_account)<>18  and length(v_account)<>19 then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号应该为'||'18或19 位,';
       elsif length(v_account)=18 and substr(v_account,7,1)<>'6' then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号第7位应该为'||'6';
       elsif length(v_account)=19 and substr(v_account,9,1)<>'8' then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号第9位应该为'||'8';
       else
          ls_code :='1';
       end if;
    end if;

    if v_type = '2' and v_bank_id = '08' then    --对私
       if length(v_account)<>13  then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号应该为'||'13位,';
       elsif length(v_account)=13 and substr(v_account,1,1)<>'8'  and substr(v_account,5,1)<>'0' then
          ls_code :='0';
          ls_desc := ls_desc||' 该帐号第1位应该为8,第5位为0';
       elsif length(v_account)=13 and substr(v_account,1,1)='8' and substr(v_account,5,1)='0' then
          ls_code :='1';
       end if;
    elsif v_type = '1' and v_bank_id = '08' then    --对公
       if length(v_account)<>13  then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号应该为'||'13 位,';
       elsif length(v_account)=13 and substr(v_account,1,1)<>'8'  and substr(v_account,5,1)<>'7' then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号第1位应该为8,第5位为7';
       elsif length(v_account)=13 and substr(v_account,1,1)='8' and substr(v_account,5,1)='7' then
          ls_code :='1';
       end if;
    end if;

    if v_type = '2' and v_bank_id = '09' then    --对私
       if length(v_account)<>10 and length(v_account)<>8 then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号应该为'||'10位或8位';
       elsif length(v_account)=10 and substr(v_account,9,2)<>'11' then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号为10位,第9-10位应该为'||'11';
       elsif length(v_account)=8 and substr(v_account,1,4)='0755' then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号为8位,0755不输入';
       else
          ls_code :='1';
       end if;
 
    elsif v_type = '1' and v_bank_id = '09' then    --对公
       if length(v_account)<>13 then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号应该为'||'13 位';
       elsif length(v_account)=10 and substr(v_account,9,2)<>'10' then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号第9-10位应该为'||'10';
       elsif length(v_account)=10 and substr(v_account,9,2)='10' then
          ls_code :='1';
       end if;
    end if;

    if v_type = '2' and v_bank_id = '10' then    --对私
       if length(v_account)<>18 then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号应该为'||'18位';
       elsif length(v_account)=18 and substr(v_account,7,1)<>'1' then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号第7位应该为'||'1';
       elsif length(v_account)=18 and substr(v_account,7,1)='1' then
          ls_code :='1';
       end if;

    elsif v_type = '1' and v_bank_id = '10' then    --对公
       if length(v_account)<>18 then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号应该为'||'18 位';
       elsif length(v_account)=18 and substr(v_account,7,1)<>'5' then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号第7位应该为'||'5';
       elsif length(v_account)=18 and substr(v_account,7,1)='5' then
          ls_code :='1';
       end if;
    end if;

    if v_type = '2' and v_bank_id = '11' then    --对私
       if length(v_account)<>20  then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号应该为'||'20位,';
       elsif length(v_account)=20 and substr(v_account,12,3)<>'351' and substr(v_account,1,7)<>'5840110' then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号第1-7 位为5840110 ,12-14位应该为'||'351';
       elsif length(v_account)=20 and substr(v_account,12,3)='351' and substr(v_account,1,7)='5840110' then
          ls_code :='1';
       end if;
    elsif v_type = '1' and v_bank_id = '11' then    --对公
       if length(v_account)<>20  then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号应该为'||'20 位,';
       elsif length(v_account)=20 and substr(v_account,1,7)<>'5840110' and substr(v_account,12,3)='351' then
          ls_code :='0';
          ls_desc := ls_desc||' 该帐号第1-7位不应该为'||'5840110'||'第12-14位不是351';
       elsif length(v_account)=20 and substr(v_account,1,7)='5840110' and substr(v_account,12,3)<>'351' then
          ls_code :='1';
       end if;
    end if;

    if v_type = '2' and v_bank_id = '12' then    --对私
       if length(v_account)<>19 and length(v_account)<>13 then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号应该为'||'19位或13位,';
       elsif length(v_account)=19 and substr(v_account,1,4)<>'0818' then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号头4位应该为'||'0818';
       elsif (length(v_account)=19 and substr(v_account,1,4)='0818') or length(v_account)=13 then
          ls_code :='1';
       end if;
    elsif v_type = '1' and v_bank_id = '12' then    --对公
       if length(v_account)>19 then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号应该为'||'19 位以下,';
       elsif length(v_account)<=19 and substr(v_account,1,1)<>'8' then
          ls_code :='0';
          ls_desc := ls_desc||' 该帐号头1位应该为'||'8';
       elsif length(v_account)<=19 and substr(v_account,1,1)='8' then
          ls_code :='1';
       end if;
    end if;

    if v_type = '2' and v_bank_id = '15' then    --对私
       if length(v_account)<>18 then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号应该为'||'18位';
       elsif length(v_account)=18 and substr(v_account,7,1)<>'1' then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号第7位应该为'||'1';
       elsif length(v_account)=18 and substr(v_account,7,1)='1' then
          ls_code :='1';
       end if;

    elsif v_type = '1' and v_bank_id = '10' then    --对公
       if length(v_account)<>18 then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号应该为'||'18 位';
       elsif length(v_account)=18 and substr(v_account,7,1)<>'6' then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号第7位应该为'||'6';
       elsif length(v_account)=18 and substr(v_account,7,1)='6' then
          ls_code :='1';
       end if;
    end if;

    if v_type = '2' and v_bank_id = '91' then    --对私
       if length(v_account)<>18  then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号应该为'||'18位,';
       elsif length(v_account)=18 and substr(v_account,1,5)<>'60584' then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号应该头5为应为60584';
       elsif length(v_account)=18 and substr(v_account,1,5)='60584' then
          ls_code :='1';
       end if;

   elsif v_type = '1' and v_bank_id = '91' then    --对公
          ls_code :='0';
          ls_desc := ls_desc|| ls_desc||' 不开办对公托收';
   end if;

v_as_code :=ls_code;
v_as_desc :=ls_desc;
END;
/