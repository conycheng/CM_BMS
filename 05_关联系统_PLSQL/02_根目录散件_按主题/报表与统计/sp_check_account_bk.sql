-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
--internet代理服务银行帐号检查
--kevi 1998.03.19
--参数 v_type(对公对私) v_bank_id(银行代码) v_account(银行帐号)

CREATE OR REPLACE PROCEDURE sp_check_account (
    v_type        IN  VARCHAR2,
    v_bank_id     IN  VARCHAR2,
    v_account     IN  VARCHAR2,
    v_as_code     OUT VARCHAR2,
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
       else
          ls_code :='1';
       end if;
    elsif v_type = '1' and v_bank_id = '02' then    --对公
       if length(v_account)<>11 then
          ls_code :='0';
          ls_desc := ls_desc||' 该帐号应该为'||'11 位';
       else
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
          ls_desc := ls_desc||' 该帐号头5位应该为'||'63584'||' 第10,11位应该是21';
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
          ls_desc := ls_desc||' 该帐号第5位应该为'||'1';
       elsif length(v_account)=13 and substr(v_account,5,1)='1' then
          ls_code :='1';
       end if;
    elsif v_type = '1' and v_bank_id = '04' then    --对公
       if length(v_account)<>13  then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号应该为'||'13 位,';
       elsif length(v_account)=13 and substr(v_account,5,1)<>'0' then
          ls_code :='0';
          ls_desc := ls_desc||' 该帐号第5位应该为'||'0';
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
       if length(v_account)<>15  then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号应该为'||'15 位,';
       elsif length(v_account)=15 and substr(v_account,4,3)<>'002' and  substr(v_account,7,3)<>'507' then
          ls_code :='0';
          ls_desc := ls_desc||' 该帐号第4-6位应该为'||'002';
       elsif  length(v_account)=15 and substr(v_account,4,3)='002' and  substr(v_account,7,3)='507' then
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
       elsif length(v_account)=13 and substr(v_account,1,1)<>'6' then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号第1位应该为'||'6';
       elsif length(v_account)=13 and substr(v_account,1,1)='6' then
          ls_code :='1';
       end if;
    end if;

    if v_type = '2' and v_bank_id = '07' then    --对私
       if length(v_account)<>18  then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号应该为'||'18位,'||' 该帐号第7位应该为'||'1';
       elsif length(v_account)=18 and substr(v_account,7,1)<>'1' then
          ls_code :='0';
          ls_desc := ls_desc||' 该帐号第7位应该为'||'1';
       elsif length(v_account)=18 and substr(v_account,7,1)='1' then
          ls_code :='1';
       end if;
    elsif v_type = '1' and v_bank_id = '07' then    --对公
       if length(v_account)<>18  then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号应该为'||'18 位,';
       elsif length(v_account)=18 and substr(v_account,7,1)<>'6' then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号第7位应该为'||'6';
       elsif length(v_account)=18 and substr(v_account,7,1)='6' then
          ls_code :='1';
       end if;
    end if;

    if v_type = '2' and v_bank_id = '08' then    --对私
       if length(v_account)<>13  then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号应该为'||'13位,';
       elsif length(v_account)=13 and substr(v_account,5,1)<>'0' then
          ls_code :='0';
          ls_desc := ls_desc||' 该帐号第5位应该为'||'0';
       elsif length(v_account)=13 and substr(v_account,5,1)='0' then
          ls_code :='1';
       end if;
    elsif v_type = '1' and v_bank_id = '08' then    --对公
       if length(v_account)<>13  then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号应该为'||'13 位,';
       elsif length(v_account)=13 and substr(v_account,5,1)<>'7' then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号第5位应该为'||'7';
       elsif length(v_account)=13 and substr(v_account,5,1)='7' then
          ls_code :='1';
       end if;
    end if;

    if v_type = '2' and v_bank_id = '09' then    --对私
       if length(v_account)<>10  then
          if length(v_account)<>8 then
             ls_code :='0';
             ls_desc := ls_desc|| ' 该帐号应该为'||'8或10位';
          else
             ls_code :='1';
          end if;
       else
          ls_code :='1';
       end if;
 
    elsif v_type = '1' and v_bank_id = '09' then    --对公
       if length(v_account)<>13 then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号应该为'||'13 位';
       else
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
       elsif length(v_account)=20 and substr(v_account,12,3)<>'351' then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号第12-14位应该为'||'351';
       elsif length(v_account)=20 and substr(v_account,12,3)='351' then
          ls_code :='1';
       end if;
    elsif v_type = '1' and v_bank_id = '11' then    --对公
       if length(v_account)<>20  then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号应该为'||'20 位,';
       elsif length(v_account)=20 and substr(v_account,12,3)<>'351' then
          ls_code :='0';
          ls_desc := ls_desc||' 该帐号第12-14位不应该为'||'351';
       elsif length(v_account)=20 and substr(v_account,12,3)='351' then
          ls_code :='1';
       end if;
    end if;

    if v_type = '2' and v_bank_id = '12' then    --对私
       if length(v_account)<>19  then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号应该为'||'19位,';
       elsif length(v_account)=19 and substr(v_account,1,6)<>'081818' then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号头6位应该为'||'081818';
       elsif length(v_account)=19 and substr(v_account,1,6)='081818' then
          ls_code :='1';
       end if;
    elsif v_type = '1' and v_bank_id = '12' then    --对公
       if length(v_account)<>19 then
          ls_code :='0';
          ls_desc := ls_desc|| ' 该帐号应该为'||'19 位,';
       elsif length(v_account)=19 and substr(v_account,1,5)<>'01201' then
          ls_code :='0';
          ls_desc := ls_desc||' 该帐号头5位应该为'||'01201';
       elsif length(v_account)=19 and substr(v_account,1,5)='01201' then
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