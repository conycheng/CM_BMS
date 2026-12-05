-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_sz_evening_paper_sms_do
( 
 --客户终端号码 
 in_gsm_no          in  varchar2, 
 --客户接入号码 
 in_dst_no          in  varchar2, 
 --客户输入操作码 
 in_act_code        in  varchar2, 
 --输出参数 
 out_response       out  varchar2 
) 

--发'ZQ'到’0958066','801866'深圳晚报欧竞赛
is 
  ls_gsm_no         varchar2(21); 
  ls_out_act_code   varchar2(150); 
  ls_act_code      varchar2(150); 
 
  ls_fee_type       varchar2(3); 
  ls_fee_code       varchar2(3); 
 
  ls_service_id     varchar2(50); 
 
  ls_out_content   varchar2(200); 
  ls_temp_content   varchar2(200); 
  ls_out_response   varchar2(10); 
 
  ls_dst_no         varchar2(21); 
 
  ls_temp         varchar2(200); 
 
  ls_1              number(8); 
  ls_2              number(8); 
  ls_3              number(8); 
  ls_a              varchar2(20); 
  ls_b              varchar2(20); 
  ls_c              varchar2(20); 
  ls_d              varchar2(20); 
   
  ls_e              varchar2(20); 
  ls_f              varchar2(20); 
 
  ls_sn             varchar2(20); 
 
  ls_integral       number(8); 
  ls_memo           varchar2(4); 
 
  ls_sysdate        varchar2(8); 
  ls_dst_no_temp varchar2(21);
  ls_temp_str	      varchar2(140);
  ls_smscenterid varchar2(21);
 
/*procedure sp_get_xqtype
(v_gsm_no in varchar2,
 v_xqtype out varchar2,
 v_interesting out varchar2)
is 
begin
  select xq_type,interesting into v_xqtype,v_interesting from mlogic_xq_type 
    where interesting is not null
    and (xq_type not in (select xq_type from mlogic_xq_cust where gsm_no = v_gsm_no))
    and rownum =1; 
exception 
  when others then
  v_xqtype := '0';  
end; */

procedure sp_get_xqtype
(v_gsm_no in varchar2,
 v_xqtype out varchar2,
 v_interesting out varchar2)
is
cursor c_xq is 
  select * from mlogic_xq_type where (interesting is not null)
    and (xq_type not in (select xq_type from mlogic_xq_cust where gsm_no = v_gsm_no));
    
m_xq mlogic_xq_type%rowtype;
t_xq_id number(3);
t_xq_id_random number(3);

begin
  delete from mlogic_xq_random where gsm_no = v_gsm_no;
  t_xq_id := 1;
  open c_xq;
  loop
    fetch c_xq into m_xq; 
    exit when c_xq%notfound;
    insert into mlogic_xq_random values(v_gsm_no,t_xq_id,m_xq.xq_type);
    t_xq_id := t_xq_id + 1;
  end loop;
  close c_xq;  
--  dbms_random.seed(12345678);
--  dbms_random.seed(TO_CHAR(SYSDATE,'MM-DD-YYYY HH24:MI:SS'));
  t_xq_id_random := trunc(dbms_random.value(1,t_xq_id)); 
  select xq_type into v_xqtype from mlogic_xq_random 
    where gsm_no = v_gsm_no and xq_id = t_xq_id_random;
  select interesting into v_interesting from mlogic_xq_type where xq_type = v_xqtype;  
  commit;  
exception
  when others then
  v_xqtype := '0';
  rollback;
end;



 
  begin 
  --入参数赋值 
  ls_gsm_no   := ltrim(rtrim(in_gsm_no)); 
  --针对客户输入内容转换大写 
  ls_out_act_code :=UPPER(ltrim(rtrim(in_act_code))); 
 
  ls_dst_no   :=ltrim(rtrim(in_dst_no)); 
 
  ls_sysdate  := to_char(trunc(sysdate),'YYYYMMDD'); 
  
  if ls_dst_no like '09580%' then
    ls_smscenterid := '09580';
  end if;

  if ls_dst_no like '8018%' then
    ls_smscenterid := '8018';
  end if;


 
  --客户上行记录 
  Insert into mlogic_mot_log 
  (sid, 
  gsm_no, 
  mo_flag, 
  service_type, 
  msg_type, 
  content, 
  port_id, 
  tran_date, 
  memo) 
  Values 
  (m_motsid_seq.nextval, 
  ls_gsm_no, 
  '2', 
  'PSW', 
  '01', 
  ls_out_act_code, 
  ls_dst_no, 
  SYSDATE, 
  NULL); 
  COMMIT; 
 
if    ls_sysdate = '20040612' THEN 
      ls_a := '葡萄牙'; 
      ls_b := '希腊'; 
      ls_c :='西班牙'; 
      ls_d :='俄罗斯'; 
      ls_sn := '1'; 
ELSIF ls_sysdate = '20040613' THEN 
      ls_sn := '2'; 
      ls_a :='瑞士'; 
      ls_b :='克罗地亚'; 
      ls_c :='法国'; 
      ls_d :='英格兰'; 
ELSIF ls_sysdate = '20040614' THEN 
      ls_sn := '3'; 
      ls_a :='丹麦'; 
      ls_b :='意大利'; 
      ls_c :='瑞典'; 
      ls_d :='保加利亚'; 
ELSIF ls_sysdate = '20040615' THEN 
      ls_sn := '4'; 
      ls_a :='德国'; 
      ls_b :='荷兰'; 
      ls_c :='捷克'; 
      ls_d :='拉脱维亚'; 
ELSIF ls_sysdate = '20040616' THEN 
      ls_sn := '5'; 
      ls_a :='希腊'; 
      ls_b :='西班牙'; 
      ls_c :='俄罗斯'; 
      ls_d :='葡萄牙'; 
ELSIF ls_sysdate = '20040617' THEN 
      ls_sn := '6'; 
      ls_a :='英格兰'; 
      ls_b :='瑞士'; 
      ls_c :='克罗地亚'; 
      ls_d :='法国'; 
ELSIF ls_sysdate = '20040618' THEN 
      ls_sn := '7'; 
      ls_a :='保加利亚'; 
      ls_b :='丹麦'; 
      ls_c :='意大利'; 
      ls_d :='瑞典'; 
ELSIF ls_sysdate = '20040619' THEN 
      ls_sn := '8'; 
      ls_a :='拉脱维亚'; 
      ls_b :='德国'; 
      ls_c :='荷兰'; 
      ls_d :='捷克'; 
ELSIF ls_sysdate = '20040620' THEN 
      ls_sn := '9'; 
      ls_a :='西班牙'; 
      ls_b :='葡萄牙'; 
      ls_c :='俄罗斯'; 
      ls_d :='希腊'; 
ELSIF ls_sysdate = '20040621' THEN 
      ls_sn := '10'; 
      ls_a :='克罗地亚'; 
      ls_b :='英格兰'; 
      ls_c :='瑞士'; 
      ls_d :='法国'; 
ELSIF ls_sysdate = '20040622' THEN 
      ls_sn := '11'; 
      ls_a :='意大利'; 
      ls_b :='保加利亚'; 
      ls_c :='丹麦'; 
      ls_d :='瑞典'; 
ELSIF ls_sysdate = '20040623' THEN 
      ls_sn := '12'; 
      ls_a :='荷兰'; 
      ls_b :='拉脱维亚'; 
      ls_c :='德国'; 
      ls_d :='捷克'; 
 
ELSIF ls_sysdate = '20040624' THEN 
      ls_sn := '13'; 
      ls_e :='葡萄牙'; 
      ls_f :='英格兰'; 
       
ELSIF ls_sysdate = '20040625' THEN 
      ls_sn := '14'; 
      ls_e :='法国'; 
      ls_f :='希腊'; 
       
ELSIF ls_sysdate = '20040626' THEN 
      ls_sn := '15'; 
      ls_e :='瑞典'; 
      ls_f :='荷兰'; 
 
ELSIF ls_sysdate = '20040627' THEN 
      ls_sn := '16'; 
      ls_e :='捷克'; 
      ls_f :='丹麦'; 
       
ELSIF sysdate < to_date('20040701','YYYYMMDD') THEN 
      ls_sn := '15'; 
      ls_e :='捷克'; 
      ls_f :='丹麦';             
             
end if; 
 
  begin 
 
  if not ( 
          ls_out_act_code in ('ZQ','Y','N','A','B','C') 
          ) 
          THEN 
          ls_fee_type := '01'; 
          ls_fee_code := '00'; 
          ls_service_id := 'PSW'; 
          ls_out_content := '您输入的格式不对,请回复ZQ参与"深圳晚报"欧锦赛有奖竞猜活动.'; 
          Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid, 
          data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery) 
          Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_dst_no, 
          0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0); 
          commit; 
          out_response := '0'; 
          return; 
  end if; 
  --用户一级菜单的判断 
  if ls_out_act_code = 'ZQ' THEN 
     ls_fee_type := '01'; 
      ls_fee_code := '00'; 
      ls_service_id := 'PSW'; 
      ls_out_content := '看深圳晚报欧锦赛,大兴丰田汽车送大奖.每积100分就多一次中奖机会.资费1.00元/条,回复Y开始竞猜.本条免费.客服电话95803322'; 
      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid, 
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery) 
      Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_dst_no, 
      0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0); 


--下行两性广告
      sp_get_xqtype(ls_gsm_no,ls_temp,ls_temp_str);
      if ls_temp <> '0' then
      
        ls_out_content := ls_temp_str||'M看下一条';
        ls_dst_no_temp := ls_smscenterid ||ls_temp;
        
     ls_fee_type := '01'; 
      ls_fee_code := '00'; 
      ls_service_id := 'PSW'; 

      Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid, 
      data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery) 
      Values(sid_seq.nextval,'cmims','0',ls_dst_no_temp,ls_gsm_no,ls_out_content,ls_dst_no, 
      0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0); 
      end if;
      
      
      commit; 
      out_response := '0'; 
      return; 
  elsif ls_out_act_code = 'Y' THEN 
        ls_fee_type := '02'; 
        ls_fee_code := '100'; 
        ls_service_id := 'SHSAS'; 
        begin 
             select gsm_no,memo 
             into ls_gsm_no,ls_memo 
             from mlogic_epaper 
             where gsm_no = ls_gsm_no and memo like 'N%' and ans_id = ls_sn; 
        exception when others then 
             if sysdate < to_date('20040624','YYYYMMDD')  
                then 
                Insert into mlogic_epaper 
                values (ls_gsm_no,sysdate,null,null,ls_sn,null,'NO1',0); 
                ls_out_content := to_char(trunc(sysdate + 1),'MM-DD')||'日:'||ls_a||'队与'||ls_b||'队比赛?请选择:A'||ls_a||'队赢 B'||ls_b||'队赢 C平局'; 
                Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid, 
                data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery) 
                Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_dst_no, 
                0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0); 
                commit; 
                out_response := '0'; 
                return; 
             --四分之一决赛 
             elsif ( sysdate < to_date('20040628','YYYYMMDD') and  
                     sysdate > to_date('20040624','YYYYMMDD')  
                   ) 
                   then      
                   Insert into mlogic_epaper values (ls_gsm_no,sysdate,null,null,ls_sn,null,'NO1',0); 
                   ls_out_content := to_char(trunc(sysdate + 1),'MM-DD')||'日:'||ls_e||'队与'||ls_f||'队比赛?请选择:A'||ls_e||'队赢 B'||ls_f||'队赢 C平局'; 
                   Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid, 
                   data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery) 
                   Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_dst_no, 
                   0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0); 
                   commit; 
                   out_response := '0'; 
                   return; 
             end if;     
        end; 
         
        if sysdate < to_date('20040624','YYYYMMDD')  then 
           if ls_memo = 'NO1' THEN 
              update mlogic_epaper set memo = 'NO2' WHERE GSM_NO = ls_gsm_no and ans_id = ls_sn;commit; 
              ls_out_content := to_char(trunc(sysdate + 1),'MM-DD')||'日:'||ls_c||'队与'||ls_d||'队比赛?请选择:A'||ls_c||'队赢 B'||ls_d||'队赢 C平局'; 
           elsif ls_memo = 'NO2' THEN 
                 update mlogic_epaper set memo = 'NO3' WHERE GSM_NO = ls_gsm_no and ans_id = ls_sn;commit; 
                 ls_out_content := to_char(trunc(sysdate + 1),'MM-DD')||'日:'||ls_a||'队与'||ls_b||'队比赛?请选择:A'||ls_a||'队赢 B'||ls_b||'队赢 C平局'; 
           elsif ls_memo like 'NO_' THEN 
                 ls_memo := 'NO'||TO_CHAR((TO_NUMBER(SUBSTR(ls_memo,3)) + 1 )); 
                 update mlogic_epaper set memo = ls_memo WHERE GSM_NO = ls_gsm_no and ans_id = ls_sn;commit; 
                 begin 
                     select quest_cont||'A.'||sel_one||' B.'||sel_two||' C.'||sel_tree into ls_out_content from g_csl_quest 
                     where quest_id = '30'||TO_CHAR((TO_NUMBER(SUBSTR(ls_memo,3)) - 3 )); 
                 exception when others then 
                     update mlogic_epaper set memo = 'NO2' WHERE GSM_NO = ls_gsm_no and ans_id = ls_sn;commit; 
                     ls_out_content := to_char(trunc(sysdate + 1),'MM-DD')||'日:'||ls_a||'队与'||ls_b||'队比赛?请选择:A'||ls_a||'队赢 B'||ls_b||'队赢 C平局'; 
                 end; 
           elsif ls_memo like 'NO__' THEN 
                 ls_memo := 'NO'||TO_CHAR((TO_NUMBER(SUBSTR(ls_memo,3)) + 1 )); 
                 update mlogic_epaper set memo = ls_memo WHERE GSM_NO = ls_gsm_no and ans_id = ls_sn;commit; 
                 begin 
                     select quest_cont||'A.'||sel_one||' B.'||sel_two||' C.'||sel_tree into ls_out_content 
                     from g_csl_quest 
                     where quest_id = '3'||TO_CHAR((TO_NUMBER(SUBSTR(ls_memo,3)) -3 )); 
                 exception when others then 
                     update mlogic_epaper set memo = 'NO2' WHERE GSM_NO = ls_gsm_no and ans_id = ls_sn;commit; 
                     ls_out_content := to_char(trunc(sysdate + 1),'MM-DD')||'日:'||ls_a||'队与'||ls_b||'队比赛?请选择:A'||ls_a||'队赢 B'||ls_b||'队赢 C平局'; 
                 end; 
           else 
                 update mlogic_epaper set memo = 'NO1' WHERE GSM_NO = ls_gsm_no;commit; 
                 ls_fee_type := '02';ls_fee_code := '100';ls_service_id := 'SHSAS';ls_out_content := '欢迎参加其他足球知识问答!谢谢!'; 
           END IF; 
           Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid, 
           data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery) 
           Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_dst_no, 
           0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0); 
           commit; 
           out_response := '0'; 
           return; 
        --四分之一决赛 
        elsif ( sysdate < to_date('20040628','YYYYMMDD') and sysdate > to_date('20040624','YYYYMMDD') ) then  
              if ls_memo in ('NO1','NO2') THEN 
                 ls_memo := 'NO3'; 
                 update mlogic_epaper set memo = ls_memo WHERE GSM_NO = ls_gsm_no and ans_id = ls_sn;commit; 
                 begin 
                     select quest_cont||'A.'||sel_one||' B.'||sel_two||' C.'||sel_tree into ls_out_content from g_csl_quest 
                     where quest_id = '30'||TO_CHAR((TO_NUMBER(SUBSTR(ls_memo,3)) - 3 )); 
                 exception when others then 
                     update mlogic_epaper set memo = 'NO1' WHERE GSM_NO = ls_gsm_no and ans_id = ls_sn;commit; 
                     ls_out_content := to_char(trunc(sysdate + 1),'MM-DD')||'日:'||ls_e||'队与'||ls_f||'队比赛?请选择:A'||ls_e||'队赢 B'||ls_f||'队赢 C平局'; 
                 end; 
              elsif ls_memo like 'NO_' THEN 
                 ls_memo := 'NO'||TO_CHAR((TO_NUMBER(SUBSTR(ls_memo,3)) + 1 )); 
                 update mlogic_epaper set memo = ls_memo WHERE GSM_NO = ls_gsm_no and ans_id = ls_sn;commit; 
                 begin 
                     select quest_cont||'A.'||sel_one||' B.'||sel_two||' C.'||sel_tree into ls_out_content from g_csl_quest 
                     where quest_id = '30'||TO_CHAR((TO_NUMBER(SUBSTR(ls_memo,3)) - 3 )); 
                 exception when others then 
                     update mlogic_epaper set memo = 'NO1' WHERE GSM_NO = ls_gsm_no and ans_id = ls_sn;commit; 
                     ls_out_content := to_char(trunc(sysdate + 1),'MM-DD')||'日:'||ls_e||'队与'||ls_f||'队比赛?请选择:A'||ls_e||'队赢 B'||ls_f||'队赢 C平局'; 
                 end; 
              elsif ls_memo like 'NO__' THEN 
                 ls_memo := 'NO'||TO_CHAR((TO_NUMBER(SUBSTR(ls_memo,3)) + 1 )); 
                 update mlogic_epaper set memo = ls_memo WHERE GSM_NO = ls_gsm_no and ans_id = ls_sn;commit; 
                 begin 
                     select quest_cont||'A.'||sel_one||' B.'||sel_two||' C.'||sel_tree into ls_out_content 
                     from g_csl_quest 
                     where quest_id = '3'||TO_CHAR((TO_NUMBER(SUBSTR(ls_memo,3)) -3 )); 
                 exception when others then 
                     update mlogic_epaper set memo = 'NO1' WHERE GSM_NO = ls_gsm_no and ans_id = ls_sn;commit; 
                     ls_out_content := to_char(trunc(sysdate + 1),'MM-DD')||'日:'||ls_e||'队与'||ls_f||'队比赛?请选择:A'||ls_e||'队赢 B'||ls_f||'队赢 C平局'; 
                 end; 
              else 
                 update mlogic_epaper set memo = 'NO1' WHERE GSM_NO = ls_gsm_no;commit; 
                 ls_fee_type := '02';ls_fee_code := '100';ls_service_id := 'SHSAS';ls_out_content := '欢迎参加其他足球知识问答!谢谢!'; 
              end if;    
        end if; 
  elsif ls_out_act_code = 'N' THEN 
        ls_fee_type := '01';ls_fee_code := '00';ls_service_id := 'PSW'; 
        ls_out_content := '精彩赛事不容错过,诱人奖品垂手可得,赶快回复Y开始竞猜吧.本条免费.客服电话95803322'; 
        Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid, 
        data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery) 
        Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_dst_no, 
        0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0); 
        commit; 
        out_response := '0'; 
        return; 
  elsif ls_out_act_code in ('A','B','C') THEN 
        IF sysdate < to_date('20040624','YYYYMMDD') THEN 
           begin 
             select gsm_no,memo into ls_gsm_no,ls_memo from mlogic_epaper 
             where gsm_no = ls_gsm_no and ( memo like 'N%' ) AND ans_id = ls_sn; 
           exception when others then 
             ls_fee_type := '01';ls_fee_code := '00';ls_service_id := 'PSW'; 
             ls_out_content := '精彩赛事不容错过,诱人奖品垂手可得,赶快回复Y开始竞猜吧.本条免费.客服电话95803322'; 
             Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid, 
             data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery) 
             Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_dst_no, 
             0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0); 
             commit; 
             out_response := '0'; 
             return; 
           end ; 
           ls_fee_type := '02';ls_fee_code := '100';ls_service_id := 'SHSAS'; 
           update mlogic_epaper set ans_memo = ls_out_act_code,integral = integral + 100 
           where gsm_no = ls_gsm_no and ans_id = ls_sn; 
           COMMIT; 
           select sum(integral) into ls_integral from mlogic_epaper where gsm_no = ls_gsm_no; 
           IF ls_memo = 'NO1' THEN 
            if ls_out_act_code = 'A' then 
               update mlogic_epaper_memo set no1 = no1 + 1 where sn = ( 2*ls_sn - 1 ); 
               commit; 
            elsif ls_out_act_code = 'B' then 
                  update mlogic_epaper_memo set no2 = no2 + 1 where sn =  ( 2*ls_sn - 1 ); 
                  commit; 
            elsif ls_out_act_code = 'C' then 
                  update mlogic_epaper_memo set no3 = no3 + 1 where sn =  ( 2*ls_sn - 1 ); 
                  commit; 
            end if; 
           ELSIF ls_memo = 'NO2' THEN 
            if ls_out_act_code = 'A' then 
               update mlogic_epaper_memo set no1 = no1 + 1 where sn = ( 2*ls_sn ); 
               commit; 
            elsif ls_out_act_code = 'B' then 
                  update mlogic_epaper_memo set no2 = no2 + 1 where sn = ( 2*ls_sn ); 
                  commit; 
            elsif ls_out_act_code = 'C' then 
                  update mlogic_epaper_memo set no3 = no3 + 1 where sn = ( 2*ls_sn ); 
                  commit; 
            end if; 
           ELSE 
            select ans into ls_temp 
            from g_csl_quest 
            where quest_id = TO_CHAR(300 + ((TO_NUMBER(SUBSTR(ls_memo,3)) -3 ))); 
            if ls_temp <> ls_out_act_code then 
               ls_out_content := '不好意思，这么简单的题都没有回答正确,赶快回复Y继续努力吧'; 
            else 
               ls_out_content := '恭喜你，回答正确了.诱人奖品垂手可得,赶快回复Y继续吧.'; 
            end if; 
            Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid, 
            data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery) 
            Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_dst_no, 
            0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0); 
            commit; 
            out_response := '0'; 
            return; 
           END IF; 
           if ( ls_memo = 'NO1' or ls_memo = 'NO2' ) then 
              select no1,no2,no3 into ls_1,ls_2,ls_3 from mlogic_epaper_memo where sn = (2*ls_sn - 1); 
              ls_out_content := '目前参与本活动猜'||ls_a||'队赢'||(ls_1)||'人,猜'||ls_b||'队赢'||(ls_2)||'人,猜平局有'||(ls_3)||'人.您目前积分'||ls_integral||'分,回复Y继续答题.'; 
              Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid, 
              data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery) 
              Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_dst_no, 
              0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0); 
              commit; 
              select no1,no2,no3 into ls_1,ls_2,ls_3 from mlogic_epaper_memo where sn = (2*ls_sn); 
              ls_out_content := '目前参与本活动猜'||ls_c||'队赢'||(ls_1)||'人,猜'||ls_d||'队赢'||(ls_2)||'人,猜平局有'||(ls_3)||'人.您目前积分'||ls_integral||'分,回复Y继续答题.'; 
              Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid, 
              data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery) 
              Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_dst_no, 
              0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0); 
              commit; 
              out_response := '0'; 
              RETURN; 
           end if; 
        --四分之一决赛 
        ELSIF ( sysdate < to_date('20040628','YYYYMMDD') and sysdate > to_date('20040624','YYYYMMDD') )  
              then    
              begin 
                   select gsm_no,memo into ls_gsm_no,ls_memo from mlogic_epaper 
                   where gsm_no = ls_gsm_no and ( memo like 'N%' ) AND ans_id = ls_sn; 
              exception when others then 
                        ls_fee_type := '01';ls_fee_code := '00';ls_service_id := 'PSW'; 
                        ls_out_content := '精彩赛事不容错过,诱人奖品垂手可得,赶快回复Y开始竞猜吧.本条免费.客服电话95803322'; 
                        Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid, 
                        data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery) 
                        Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_dst_no, 
                        0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0); 
                        commit; 
                        out_response := '0'; 
                        return; 
              end; 
              ls_fee_type := '02';ls_fee_code := '100';ls_service_id := 'SHSAS'; 
              update mlogic_epaper set ans_memo = ls_out_act_code,integral = integral + 100 
              where gsm_no = ls_gsm_no and ans_id = ls_sn; 
              COMMIT; 
              select sum(integral) into ls_integral from mlogic_epaper where gsm_no = ls_gsm_no; 
              IF ls_memo = 'NO1' THEN 
                 if ls_out_act_code = 'A' then 
                    update mlogic_epaper_memo set no1 = no1 + 1 where sn = ( 2*ls_sn - 1 ); 
                    commit; 
                 elsif ls_out_act_code = 'B' then 
                    update mlogic_epaper_memo set no2 = no2 + 1 where sn =  ( 2*ls_sn - 1 ); 
                    commit; 
                 elsif ls_out_act_code = 'C' then 
                    update mlogic_epaper_memo set no3 = no3 + 1 where sn =  ( 2*ls_sn - 1 ); 
                    commit; 
                 end if; 
              ELSE  
                   select ans into ls_temp from g_csl_quest 
                   where quest_id = TO_CHAR(300 + ((TO_NUMBER(SUBSTR(ls_memo,3)) -3 ))); 
                   if ls_temp <> ls_out_act_code then 
                      ls_out_content := '不好意思，这么简单的题都没有回答正确,赶快回复Y继续努力吧'; 
                   else 
                       ls_out_content := '恭喜你，回答正确了.诱人奖品垂手可得,赶快回复Y继续吧.'; 
                   end if; 
                   Insert into p_smsswitch(sid,vsp_id,ifencode,sourceno,targetno,sendcontent,smscenterid, 
                   data_type,servicetype,encodetype,feetype,feevalue,moflag,sendflag,intime,fee_user_type,delivery) 
                   Values(sid_seq.nextval,'cmims','0',ls_dst_no,ls_gsm_no,ls_out_content,ls_dst_no, 
                   0,ls_service_id,2,ls_fee_type,ls_fee_code,2,'N',sysdate,0,0); 
                   commit; 
                   out_response := '0'; 
                   return; 
              END IF; 
        end if;       
  END IF; 
--系统其他错误异常处理 
exception when others then 
     --out_response := '-1'; 
    out_response := 'ERROR:'||sqlcode||sqlerrm; 
      rollback; 
    return; 
    end; 
end ;
/

