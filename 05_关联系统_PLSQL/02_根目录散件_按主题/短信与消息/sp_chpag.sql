-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
/**********************************************
*    SP_CHANGE_PAGER_PRICE
*    Created by: Pony   96.5.27
*    Last Updated: Pony 97.03.03
* 96.7.8:  added 7.10-7.31 change pager promotion event
* 96.7.9:  added the HKD price of promotion event
* 96.9...  expand the promotion period to 9.30 
* 96.10.3  expand the promotion period to 11.5  
           and change the src of pager to any model and
           the dest model add the CASIO chinese model. 
  96.10.28 when change same model and used_mon < 1, free charge
           -- calc two charges and choose the cheapest.
  96.11.8  extent the promotion date to 12.5
  96.11.14 add the change pager of JinRong pager
  96.12.10 extent promotion date to 97.07.01
  97.03.03 add grand stock pager change promotion price: PGCPC2->PGCPC1 is 680
  97.03.28 transfer an_differ_price to an_depre_price
  97.05.14 modify PGCPC2 price
  97.05.19 fix the mistake of ln_differ_price...
  98.04.27 remark old out-of-date part, add new part for 4.28 promotion
**********************************************/
CREATE OR REPLACE PROCEDURE sp_change_pager_price(
      as_src_model_code  IN model.model_code%TYPE,
      as_src_freq IN freq.freq%TYPE,
      as_dest_model_code IN model.model_code%TYPE,
      as_dest_freq IN freq.freq%TYPE,
      ai_used_mon IN NUMBER,
      as_currency IN VARCHAR2,
      an_depre_price OUT NUMBER,
      an_differ_price OUT NUMBER,
      ai_respcode OUT NUMBER,
      as_resptext OUT VARCHAR2
) IS
ln_disc NUMBER(4,2);
ln_src_pager_price NUMBER(7,2);
ln_dest_pager_price NUMBER(7,2);
ls_src_pager_class  VARCHAR2(1);
ls_dest_pager_class VARCHAR2(1);
-- ls_dest_freq_type VARCHAR2(1);
ls_debug VARCHAR2(100);
ln_free_depre_flag NUMBER(1);
ldt_sysdate DATE;
ln_depre_price NUMBER;  -- 97.03.28
ln_differ_price NUMBER; -- added

BEGIN
    -- Pony + 96.7.8
    SELECT sysdate INTO ldt_sysdate FROM dual;
 
    if as_src_model_code <> 'PGNED1' AND as_src_model_code <> 'PGNED6' then
       -- fetch new and old pager prices
       ls_debug := 'Select curr_price from pager_price where model_code = ' ||
           as_src_model_code || '...';
       SELECT curr_price
           INTO ln_src_pager_price
           FROM pager_price
           WHERE model_code = as_src_model_code AND
                 currency = as_currency AND
                 type = '1';
    end if;
    ls_debug := 'Select curr_price from pager_price where model_code = ' ||
                as_dest_model_code || '...';
    SELECT curr_price
        INTO ln_dest_pager_price
        FROM pager_price
        WHERE model_code = as_dest_model_code AND
              currency = as_currency AND
              type = '1';
    ls_debug := 'Select pager_class from pager_model where model_code = ' ||
                as_src_model_code;
    SELECT pager_class
	INTO ls_src_pager_class
	FROM pager_model
	WHERE model_code = as_src_model_code;

    ls_debug := 'Select pager_class from pager_model where model_code = ' ||
                as_dest_model_code;
    SELECT pager_class
	INTO ls_dest_pager_class
	FROM pager_model
	WHERE model_code = as_dest_model_code;

    ln_depre_price  := 0;
    ln_differ_price := 0;
 
    -- if same model and within 1 month, then free charge! 96.10.28
    if as_src_model_code = as_dest_model_code and ai_used_mon < 1 then
       ln_depre_price  := 0;
       ln_differ_price := 0;
    -- if is NEC model
    elsif as_src_model_code = 'PGNED1' OR as_src_model_code = 'PGNED6' then
       if ai_used_mon >= 36 then
          ln_disc := 0.6;
       elsif ai_used_mon >= 24 and ai_used_mon < 36 then
          ln_disc := 0.5;
       elsif ai_used_mon >= 12 and ai_used_mon <= 24 then
          ln_disc := 0.4;
       else
          ln_disc := 1.0;
       end if;
       ln_depre_price := ln_dest_pager_price * ln_disc;
    /***************** out-of-date 98.04.27 remark it
    -- Pony + 96.7.8
    elsif ldt_sysdate > to_date('1996.07.10','YYYY.MM.DD') and
          ldt_sysdate < to_date('1997.07.01','YYYY.MM.DD') and
          (as_dest_model_code like 'PGCAC%' or as_dest_model_code like 'PGPAC%') 
	 then

       if ls_src_pager_class = 'D' then
          if as_currency = 'R' then
             ln_depre_price := 680;
          else
             ln_depre_price := 620;
          end if;
       else
          if as_currency = 'R' then
             ln_depre_price := 480;
          else
             ln_depre_price := 440;
          end if;
       end if;
    *************/
    -- kevin + 99.5.14
    elsif ldt_sysdate > to_date('1999.05.14','YYYY.MM.DD') and
          ldt_sysdate < to_date('1999.07.01','YYYY.MM.DD') and
          (as_dest_model_code ='PGMOC13') then
	  if as_currency = 'R' then
             ln_depre_price := 660;
          else
             ln_depre_price := 660;
          end if;

    -- JinRong pager 
    elsif as_dest_model_code = 'PGCPC1' then
       if as_src_model_code = 'PGCPC1' and ai_used_mon < 6 then /* must same model*/
          ln_depre_price := 0;
       elsif as_src_model_code = 'PGCPC2' then
          ln_depre_price := 550;   /* 97.05.14 */
       else      
         if ls_src_pager_class = 'D' then
            ln_depre_price := 1180;
         else
            ln_depre_price := 980;
         end if; 
       end if;
    -- 98.04.27 + for 4.28 promotion
    elsif ldt_sysdate > to_date('1998.04.28','YYYY.MM.DD') and
          ldt_sysdate < to_date('1998.07.01','YYYY.MM.DD') and 
          (as_dest_model_code = 'PGMOD2' or 	-- JiaQiang BaDa RMB530
          as_dest_model_code = 'PGMOD8' or 	-- JinQu BaDa    RMB380
          as_dest_model_code = 'PGMOD17') then 	-- JinQu 288     RMB380 

       if as_dest_model_code = 'PGMOD2' then
          ln_depre_price := 530; 
       else
          ln_depre_price := 380;
       end if;
   
    else -- other pager_model
       ln_free_depre_flag := 0;
       if ai_used_mon >= 36 then
          ln_depre_price := 700;
       elsif ai_used_mon >= 24 and ai_used_mon < 36 then
          ln_depre_price := 500;
       elsif ai_used_mon >= 12 and ai_used_mon < 24 then
          ln_depre_price := 400; 
       elsif ai_used_mon >= 6 and ai_used_mon < 12 then
          ln_depre_price := 300;
       else
          ln_depre_price := 0;
          ln_free_depre_flag := 1;
       end if;

       if ln_dest_pager_price > ln_src_pager_price then
          -- 97.03.28 
          --an_differ_price := (ln_dest_pager_price - ln_src_pager_price);
          --ln_depre_price := (ln_dest_pager_price - ln_src_pager_price);
          ln_differ_price  := (ln_dest_pager_price - ln_src_pager_price);
       end if;
    end if;
    
    -- 97.03.28 transfer all price to differ_price
    an_differ_price := ln_differ_price + ln_depre_price;
    an_depre_price  := 0;

    ai_respcode := 0;
    as_resptext := 'OK';

EXCEPTION
   WHEN OTHERS THEN
      ai_respcode := SQLCODE;
      as_resptext := ls_debug;
END;

/
   
