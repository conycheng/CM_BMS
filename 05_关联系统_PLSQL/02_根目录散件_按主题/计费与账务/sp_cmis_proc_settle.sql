-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.

/**************************************************
 * sp_cmis_proc_settle 该过程完成每月计费，
 * 每月2号早上3：00执行
 *
 *
 ****************************************************/

create or replace procedure sp_cmis_proc_settle
(
  str_month	in	varchar2 default to_char( sysdate, 'YYYY-MM' ),
  rtn_code  out varchar2
) is

	-- 得到用户曾接收的服务类型和条数
	cursor	get_user_msg( cur_settle_months varchar2 ) is
	select	m_msglog.user_no, m_sertype.fee_type, count(m_msglog.user_no ) total_msg
	from    m_msglog,m_sertype
	where   upper( m_msglog.due_flag ) = 'Y'
	and     to_char( m_msglog.due_date, 'YYYY-MM' ) = cur_settle_months
	and     m_msglog.msg_type = m_sertype.ser_type
 -- and     m_sertype.fee_type = '004'
  group   by m_msglog.user_no,m_sertype.fee_type;

	-- 得到用户所选服务信息，业务代码（用于天气预报）
	cursor	get_tq_type( cur_city_id varchar2 ) is
	select	s.ser_type, s.pay_type, s.prepay_price, s.sin_price, s.free_num
	from    m_sertype s
	where   s.serviceid  = cur_city_id;

  -- 得到用户所选服务信息，业务代码
	cursor	get_ser_type( cur_fee_type varchar2 ) is
	select	s.ser_type, s.pay_type, s.prepay_price, s.sin_price, s.free_num
	from    m_sertype s
	where   s.fee_type  = cur_fee_type;

	--  得到用户手机号码的city_id
	cursor	get_city_id(cur_city_id varchar2) is
	select	city_id
	from    xmi_userno
	where   gsm_no = cur_city_id;

	user_msg_rec		get_user_msg%rowtype;
	tq_type_rec     get_tq_type%rowtype;
  qt_type_rec     get_ser_type%rowtype;
	city_id_rec			get_city_id%rowtype;

	gsm_no				      varchar2(7);
	this_free_num		    integer;

	this_pay_type		    m_sertype.pay_type%TYPE;
	this_ser_type		    m_sertype.ser_type%TYPE;
  this_sin_price      m_sertype.sin_price%TYPE;
  this_prepay_price   m_sertype.prepay_price%TYPE;
	this_gsm_no			    m_settle.gsm_no%TYPE;
	this_msg_num		    m_settle.msg_num%TYPE;
	this_amount			    m_settle.amount%TYPE;
	this_fee_type		    m_settle.fee_type%TYPE;
	this_city_id		    m_settle.city_id%TYPE;
	this_settle_months	m_settle.settle_months%TYPE;
	this_open_date      xmiuser.opendate%TYPE;
  ls_debug            varchar2(200);
  ln_num              number;
  ls_num              number;

  -- the error code
  n_sqlcode      number(10);
  v_errtext	     varchar2(200);

begin
  set transaction use rollback segment r_large;
  ls_debug :='str_input error!';
	ls_num := 0;

  if str_month is null or str_month = '' then
		this_settle_months := to_char( sysdate, 'YYYY-MM' );
	else
		this_settle_months := str_month;
	end if;

  ls_debug := 'set transaction use rollback error!';

  ln_num := 0;
  ls_debug := 'open get_user_msg error!';

	open get_user_msg( this_settle_months );
	loop
    ls_num := ls_num + 1;
    ls_debug := 'fetch get_user_msg error!';
		fetch get_user_msg into user_msg_rec;
		exit when get_user_msg%NOTFOUND;
    ls_debug := 'this_gsm_no   :=  error!';
    this_gsm_no   := user_msg_rec.user_no;
    this_fee_type := user_msg_rec.fee_type;
    this_msg_num  := user_msg_rec.total_msg;
    gsm_no        := substr( this_gsm_no,1,7 );

    if this_fee_type is null or this_fee_type = '' then
      null;
    else    --业务代码不为空

      --得到城市代码
      ls_debug := 'open get_city_id( gsm_no ) error!';
      open get_city_id( gsm_no );
      ls_debug := 'fetch get_city_id error!';
      fetch get_city_id into city_id_rec;
      ls_debug := 'if get_city_id%FOUND then error!';
		  if get_city_id%FOUND then
			  this_city_id := city_id_rec.city_id;
			else
			  this_city_id := 'QT';
			end if;
			close get_city_id;

      --得到费率信息等等
      ls_debug :='open get_ser_type error!';
      open get_ser_type( this_fee_type );
      ls_debug :='fetch get_ser_type error!';
  		fetch get_ser_type into qt_type_rec;
      ls_debug :='if get_ser_type%FOUND then error!';
	  	if get_ser_type%FOUND then
		    this_amount       := 0;                         -- 初始化
			  this_ser_type     := qt_type_rec.ser_type;
        this_sin_price    := qt_type_rec.sin_price;
			  this_prepay_price := qt_type_rec.prepay_price;
        this_free_num     := qt_type_rec.free_num;
			  this_pay_type     := upper( qt_type_rec.pay_type );
			  if this_free_num is null or this_free_num = '' then
			  	this_free_num := 0;
			  end if;
      end if;
      close get_ser_type;

      if this_fee_type = '003' then   --如果是天气预报服务
        --得到天气预报免费条数
        ls_debug := 'select add_months error!';
        select add_months(trunc(to_date(this_settle_months,'yyyy-mm') ,'mon'),+1)
          -trunc(to_date(this_settle_months,'yyyy-mm'),'mon') into this_free_num from dual;
      end if;--end 天气预报

	    if this_pay_type is null or this_pay_type = '' then --默认为按条计费
 			  this_pay_type := 'I';
 			end if;

			if this_pay_type = 'D' then	                  --包月
 				if this_msg_num <= 15 then                  --小于15条，一半月租
  				this_amount := this_sin_price/2;
	  		else
 		  		if this_msg_num <= this_free_num then      --小于免费条数，收全月租
				  	this_amount := this_sin_price;
 					else                                       --超过免费条数
  					this_amount := this_sin_price +
              this_prepay_price *	( this_msg_num - this_free_num );
	  			end if;		  				--end 全月租
		  	end if;               --end 一半月租
      end if;                 --end 包月

			if this_pay_type = 'I' then	--按条计费
				if (this_msg_num - this_free_num) <= 0 then
					this_amount := 0;
				else
			  	this_amount := this_prepay_price * (this_msg_num - this_free_num);
        end if;
			end if;

      if this_amount = 0 then
         null;
      else
        ls_debug := 'insert into m_settle error!';
        insert into m_settle		--加入记录
    		  ( gsm_no, fee_type, settle_months, ser_type, msg_num, amount, city_id, settle_date )
        values
    		  ( this_gsm_no, this_fee_type, this_settle_months, this_ser_type, this_msg_num, this_amount, this_city_id, sysdate );
          ln_num := ln_num + 1;
      end if;
   	end if;    --end 业务代码不为空

 end loop;

 close get_user_msg;

 commit;
 rtn_code := '00'||' insert number = '||to_char(ln_num)||' rows = '||to_char(ls_num);
 return;

 exception when OTHERS then
  rtn_code := ls_debug||' number='||to_char(ln_num)||' rows = '||to_char(ls_num)||' '||SQLERRM;
  n_sqlcode := sqlcode;
  v_errtext := sqlerrm;
  ROLLBACK;
  insert into prog_error
    (PROGRAM_NAME,ERR_NO,ERR_TXT,RISE_TIME)
  values
    ('sp_cmis_proc_settle',n_sqlcode,v_errtext,sysdate);
  commit;

  return;

end sp_cmis_proc_settle;
/