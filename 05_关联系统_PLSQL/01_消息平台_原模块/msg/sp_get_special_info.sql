-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/* ************************************************
 * sp_get_special_info 该过程给sp_get_game_info调用，完成
 * 用户操作特殊游戏时使用
 * in parm:gsm_no,flag,act_code  out parm:socket_string,menu,comp_id,respcode
 * create by kevin 2003/03/03
 * 
 ************************************************* */
 
 CREATE OR REPLACE PROCEDURE sp_get_special_info
( v_gsmno      IN   VARCHAR2,
  v_flag       IN   VARCHAR2,  --是否第一次输入N-the first O--others
  v_actcode    IN   VARCHAR2,
  v_content    IN   VARCHAR2,
  v_socketstr  OUT  VARCHAR2,
  v_menu       OUT  VARCHAR2,
  v_comid      OUT  VARCHAR2,
  v_respcode   OUT  VARCHAR2
 )
 IS

    ls_gsmno varchar2(11);
    ls_menu  varchar2(200);
    ls_actcode varchar2(10);  --游戏代码
    ls_content varchar2(100); --用户输入内容
    ls_sendmsg varchar2(1000);
    ls_msg     varchar2(100);
    ls_id      varchar2(2);
    ls_flag  varchar2(1);
    ln_row     number;
    ln_num     number;
    ln_pos     number;
    ls_inp1    varchar2(100);
    ls_inp2    varchar2(100);
    ls_item    varchar2(20);
    ls_endflag varchar2(1);
 
    
    
    Cursor c_content(cur_actcode varchar2) is 
       Select act_num,msgcontent from g_msginfo where act_code=cur_actcode;
    Cursor c_item(cur_actcode varchar2,cur_no varchar2) is
       Select memo from g_action where act_code=cur_actcode and gsm_no=cur_no order by act_num desc;
       
 BEGIN
     ls_gsmno :=v_gsmno;
     ls_flag  :=v_flag;
     ls_actcode :=v_actcode;
     ls_content :=v_content;
     
     If ls_flag = 'N' Then   --the first play game
        begin
           delete from g_action where gsm_no = ls_gsmno and act_code=ls_actcode;
           commit;
        exception when others then
           ln_num :=0;
        end;
        begin
           select content into ls_menu from g_msgcontent where id=0 and act_code= ls_actcode;
           v_socketstr   :='*';
           v_menu        :=ls_menu;
           v_comid       :='*';
           v_respcode    :='0';
       exception when NO_DATA_FOUND then
           v_socketstr   :='*';
           v_menu        :='*';
           v_comid       :='*';
           v_respcode    :='0';
       
       end;
        
     Else                            -- not first play game
        ln_pos  :=instr(ls_content,'#',1,1);
        if ln_pos >0 then
           ls_inp1 :=substr(ls_content,1,ln_pos - 1);  --取出输入的第一个值
           ls_inp2 :=substr(ls_content,ln_pos + 1);    --第二个植
        else
           ls_inp1 :=ls_content;        
        end if;
        select count(*) into ln_num from g_action where gsm_no = ls_gsmno and act_code =ls_actcode; --已经输入了几次
        If ln_num >0 then
           open c_item(ls_actcode,ls_gsmno);
           Fetch c_item into ls_item;
           close c_item;
           
           Insert into g_action(gsm_no,act_num,act_code,msgcontent,memo)
           Values(ls_gsmno,to_char(ln_num),ls_actcode,ls_inp1,ls_item + 1);
           
           if ln_pos>0 then
              Insert into g_action(gsm_no,act_num,act_code,msgcontent,memo)
              Values(ls_gsmno,to_char(ln_num + 1),ls_actcode,ls_inp2,ls_item + 1);
           end if;
           
        Else
           Insert into g_action(gsm_no,act_num,act_code,msgcontent,memo)
           Values(ls_gsmno,to_char(ln_num),ls_actcode,ls_inp1,ln_num+2);
           
           if ln_pos>0 then
              Insert into g_action(gsm_no,act_num,act_code,msgcontent,memo)
              Values(ls_gsmno,to_char(ln_num + 1),ls_actcode,ls_inp2,ln_num+2);
           end if;
           ls_item :=to_char(ln_num + 1);
        End if;
        commit;
        
        begin
           Select end_flag, content Into ls_endflag,ls_menu From g_msgcontent
           Where id=ls_item and act_code=ls_actcode;
        exception when NO_DATA_FOUND then
              v_socketstr   :='*';
              v_menu        :='*';
             -- v_menu        :=ls_sendmsg;
              v_comid       :='*';
              v_respcode    :='0';
              return;
        end;
        if ls_endflag = 'Y' then   --该游戏输入结束
              open c_content(ls_actcode);
              ls_sendmsg :='';
              loop
                 Fetch c_content into ls_id,ls_content;
                 EXIT WHEN c_content%NOTFOUND;
                 
                 select msgcontent into ls_msg from g_action where gsm_no=ls_gsmno
                 and act_code=ls_actcode and act_num=ls_id;
                 
                 ls_sendmsg :=ls_sendmsg || ls_msg||ls_content;
/*                 
                 if length(ls_sendmsg)>50 then
                 
        			insert into p_smsswitch
        			( sid, sourceno,targetno,sendcontent,servicetype,encodetype,
        			feetype, feevalue, moflag, sendflag, intime,fee_user_type )
	        		values 
        			( sid_seq.nextval, 'NULL', ls_gsmno, substr(ls_sendmsg,1,50), 
        			'YX', '2', '02', '20','2','0',sysdate,'0'); 
                                ls_sendmsg :=substr(ls_sendmsg,51); -- 余下的
                 end if;
   */              
              end loop;
                                --最后一条短信
 /*  
        			insert into p_smsswitch
        			( sid, sourceno,targetno,sendcontent,servicetype,encodetype,
        			feetype, feevalue, moflag, sendflag, intime,fee_user_type )
	        		values 
        			( sid_seq.nextval, 'NULL', ls_gsmno, ls_sendmsg, 
        			'YX', '2', '02', '20','2','0',sysdate,'0'); 
                                ls_sendmsg :='';
                                
 */             
              close c_content;
              commit;
              v_socketstr   :='*';
              v_menu        :='*';
              v_menu        :=ls_sendmsg;
              --v_comid       :='*';
              v_respcode    :='0';
        
        else      --游戏进行中
              v_socketstr   :='*';
              v_menu        :=ls_menu;
              v_comid       :='*';
              v_respcode    :='0';
        
        end if;
            
     End if;
     
    
     
 EXCEPTION WHEN OTHERS THEN
           Rollback;
           v_socketstr :='*';
           v_menu      :='*';
           v_respcode  :='-1'||SQLERRM;
           v_comid     :='*';
           return;

 END;
/
@sp_get_game_info;