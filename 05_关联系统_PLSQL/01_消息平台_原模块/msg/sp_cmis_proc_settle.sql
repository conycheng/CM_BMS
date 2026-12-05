-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
create or replace procedure sp_cmis_proc_settle
(
	str_input	in	varchar2 default to_char( sysdate, 'YYYY-MM' ),
  rtn_code  out varchar2
) is

	-- 得到用户曾接收的服务类型和条数
	cursor	get_user_msg( cur_settle_months varchar2 ) is
	select	m_msglog.user_no, m_sertype_tq.fee_type, count(m_msglog.user_no ) total_msg
	from    m_msglog,m_sertype_tq
	where   upper( m_msglog.due_flag ) = 'Y'
	and     to_char( m_msglog.due_date, 'YYYY-MM' ) = cur_settle_months
	and     m_msglog.msg_type = m_sertype_tq.ser_type
  and     m_sertype_tq.fee_type is not null
  group   by m_msglog.user_no,m_sertype_tq.fee_type;

	-- 得到用户所选服务信息，业务代码（用于天气预报）
	cursor	get_tq_type( cur_city_id varchar2 ) is
	select	s.ser_type, s.pay_type, s.prepay_price, s.sin_price,
	        s.free_num, s.free_month
	from    m_sertype_tq s
	where   s.serviceid  = cur_city_id;

  -- 得到用户所选服务信息，业务代码（用于其他业务）
	cursor	get_qt_type( cur_fee_type varchar2 ) is
	select	s.ser_type, s.pay_type, s.prepay_price, s.sin_price,
	        s.free_num, s.free_month
	from    m_sertype_tq s
	where   s.fee_type  = cur_fee_type;

	--  得到用户手机号码的city_id
	cursor	get_city_id(cur_city_id varchar2) is
	select	city_id
	from    xmi_userno
	where   gsm_no = cur_city_id;

  --  得到用户手机号码的opendate
	cursor	get_open_date(cur_gsm_no varchar2) is
	select  opendate
  from    xmiuser
  where   user_no = cur_gsm_no;

	user_msg_rec		get_user_msg%rowtype;
	tq_type_rec     get_tq_type%rowtype;
  qt_type_rec     get_qt_type%rowtype;
	city_id_rec			get_city_id%rowtype;

	gsm_no				      varchar2(7);
	this_free_num		    integer;

	this_pay_type		    m_sertype_tq.pay_type%TYPE;
	this_ser_type		    m_sertype_tq.ser_type%TYPE;
  this_free_month     m_sertype_tq.free_month%TYPE;
  this_sin_price      m_sertype_tq.sin_price%TYPE;
  this_prepay_price   m_sertype_tq.prepay_price%TYPE;
  free_months_left    m_sertype_tq.free_month%TYPE;
	this_gsm_no			    m_settle.gsm_no%TYPE;
	this_msg_num		    m_settle.msg_num%TYPE;
	this_amount			    m_settle.amount%TYPE;
	this_fee_type		    m_settle.fee_type%TYPE;
	this_city_id		    m_settle.city_id%TYPE;
	this_settle_months	m_settle.settle_months%TYPE;
	this_open_date      xmiuser.opendate%TYPE;

begin
	if str_input is null or str_input = '' then
		this_settle_months := to_char( sysdate, 'YYYY-MM' );
	else
		this_settle_months := str_input;
	end if;

	-- 同步m_sertype和m_sertype_tq的数据
	delete m_sertype_tq;
	insert into
		m_sertype_tq(ser_type,descript,serviceid,fee_type,msg_flag,pay_type,sin_price,prepay_price,free_num,com_id)
	select ser_type,descript,serviceid,fee_type,msg_flag,pay_type,sin_price,prepay_price,free_num,com_id from m_sertype;

	open get_user_msg( this_settle_months );

	loop
		fetch get_user_msg into user_msg_rec;
		exit when get_user_msg%NOTFOUND;

    this_gsm_no   := user_msg_rec.user_no;
    this_fee_type := user_msg_rec.fee_type;
    this_msg_num  := user_msg_rec.total_msg;
    gsm_no        := substrb( this_gsm_no,1,7 );

    if this_fee_type is null or this_fee_type = '' then
      null;
    else    --业务代码不为空

      free_months_left := 0;
      --得到城市代码
      open get_city_id( gsm_no );
      fetch get_city_id into city_id_rec;

		  if get_city_id%FOUND then
			  this_city_id := city_id_rec.city_id;
			else
			  this_city_id := 'QT';
			end if;

			close get_city_id;

      --得到费率信息等等
      if this_fee_type = '003' then   --如果是天气预报服务
  			open get_tq_type( this_city_id );
	  		fetch get_tq_type into tq_type_rec;

		  	if get_tq_type%FOUND then
			    this_amount       := 0;                         -- 初始化
				  this_free_month   := tq_type_rec.free_month;
				  this_ser_type     := tq_type_rec.ser_type;
          this_sin_price    := tq_type_rec.sin_price;
				  this_prepay_price := tq_type_rec.prepay_price;
				  this_pay_type     := upper( tq_type_rec.pay_type );
          --得到天气预报免费条数
          select add_months(trunc(to_date(this_settle_months,'yyyy-mm') ,'mon'),+1)
          -trunc(to_date(this_settle_months,'yyyy-mm'),'mon') into this_free_num from dual;
        end if;

        close get_tq_type;
      else                            --其他服务
        open get_qt_type( this_fee_type );
	  		fetch get_qt_type into qt_type_rec;

		  	if get_qt_type%FOUND then
			    this_amount       := 0;                         -- 初始化
				  this_free_month   := qt_type_rec.free_month;
				  this_ser_type     := qt_type_rec.ser_type;
          this_sin_price    := qt_type_rec.sin_price;
				  this_prepay_price := qt_type_rec.prepay_price;
          this_free_num     := qt_type_rec.free_num;
				  this_pay_type     := upper( qt_type_rec.pay_type );
				  if this_free_num is null or this_free_num = '' then
				  	this_free_num := 0;
				  end if;
        end if;

        close get_qt_type;
      end if;

  		--是否有优惠期及优惠期是否已过期
      open get_open_date(this_gsm_no);
      fetch get_open_date into this_open_date;
      close get_open_date;

      if this_open_date is not null then
  		  select months_between(to_date(this_settle_months,'YYYY-MM'),trunc(this_open_date,'mon')) into free_months_left from dual;
        free_months_left := free_months_left + 1;
      end if;

			if this_free_month is null or this_free_month = 0  --无优惠
        or free_months_left > this_free_month then          --优惠过期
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
                this_prepay_price *
							( this_msg_num - this_free_num );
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

  		else          --优惠期
  		  this_amount := 0;
			end if;       --end 优惠期

    	insert into m_settle		--加入记录
    		( gsm_no, fee_type, settle_months, ser_type, msg_num, amount, city_id, settle_date )
    	values
    		( this_gsm_no, this_fee_type, this_settle_months, this_ser_type, this_msg_num, this_amount, this_city_id, sysdate );

   	end if;    --end 业务代码不为空

 end loop;

 close get_user_msg;

 commit;
 rtn_code := '00';
 return;

 exception when OTHERS then
  rtn_code := SQLERRM;
	rollback;
 	return;

end sp_cmis_proc_settle;
/
