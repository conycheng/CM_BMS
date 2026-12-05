-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE OR REPLACE PROCEDURE sp_1258_vol
 (ls_date IN VARCHAR2 default to_char(sysdate-1,'yyyy.mm.dd'))
IS

ld_sysdate	date;

ls_com_id	varchar2(5);
ls_descript	varchar2(60);

ln_temp1		number(10);
ln_temp2		number(10);
ln_temp3		number(10);
ln_temp4		number(10);

CURSOR c_net_vol IS

	SELECT distinct com_id,descript
	FROM sms_stat_vol
	WHERE report_date <= ld_sysdate and
			report_date >= ld_sysdate-1;

CURSOR c_lost_vol IS

	SELECT distinct com_id,descript
	FROM sms_add_vol
	WHERE report_date = ld_sysdate
	UNION
	SELECT distinct com_id,descript
	FROM sms_net_vol
	WHERE report_date = ld_sysdate;

BEGIN

	update sms_cust_cancel
	set com_id = 'CZYD1'
	where com_id = 'CZ';

	update sms_cust_cancel
	set com_id = 'DGYD1'
	where com_id = 'DG';

	update sms_cust_cancel
	set com_id = 'HYYD1'
	where com_id = 'HY';

	update sms_cust_cancel
	set com_id = 'HZYD1'
	where com_id = 'HZ';

	update sms_cust_cancel
	set com_id = 'JMYD1'
	where com_id = 'JM';

	update sms_cust_cancel
	set com_id = 'JYYD1'
	where com_id = 'JY';

	update sms_cust_cancel
	set com_id = 'MMYD1'
	where com_id = 'MM';

	update sms_cust_cancel
	set com_id = 'MZYD1'
	where com_id = 'MZ';

	--KEVIN+2000.11.24
	/* update sms_cust_cancel
	set com_id = 'STYD1'
	where com_id = 'ST'; */
	update sms_cust_cancel
	set com_id = 'STYD1'
	where substr(gsm_no,1,7) in
	(select gsm_no from sms_no_company where com_id = 'STYD1');
	--END +

	update sms_cust_cancel
	set com_id = 'SWYD1'
	where com_id = 'SW';

	update sms_cust_cancel
	set com_id = 'SZCM1'
	where com_id = 'CM';

	update sms_cust_cancel
	set com_id = 'SZYD1'
	where com_id = 'YDJ';

	update sms_cust_cancel
	set com_id = 'HKWB1'
	where com_id = 'WB';

	update sms_cust_cancel
	set com_id = 'YJYD1'
	where com_id = 'YJ';

	update sms_cust_cancel
	set com_id = 'YFYD1'
	where com_id = 'YF';

	update sms_cust_cancel
	set com_id = 'ZJYD1'
	where com_id = 'ZJ';

	update sms_cust_cancel
	set com_id = 'ZQYD1'
	where com_id = 'ZQ';

	update sms_cust_cancel
	set com_id = 'ZSYD1'
	where com_id = 'ZS';

	update sms_cust_cancel
	set com_id = 'ZHYD1'
	where com_id = 'ZH';

	/* 深圳润迅 */
	update sms_cust_cancel
	set com_id = 'SZCM1'
	where substrb(gsm_no,1,7) in ('1380986','1380988','1380989','1390243','1390302');
	COMMIT;

	/* 深圳大道通信 */
	update sms_cust_cancel
	set com_id = 'SZDD2'
	where substrb(gsm_no,1,7) in ('1380257');
	COMMIT;

	/* 深圳大道经济 */
	update sms_cust_cancel
	set com_id = 'SZDD1'
	where substrb(gsm_no,1,7) in ('1380253','1380256');
	COMMIT;

	/* 深圳直通通信 */
	update sms_cust_cancel
	set com_id = 'SZZT1'
	where substrb(gsm_no,1,7) in ('1360269','1380258');
	COMMIT;

	/* 惠州润迅 */
	update sms_cust_cancel
	set com_id = 'HZCM1'
	where substrb(gsm_no,1,7) in ('1380983');
	COMMIT;

	/* 汕头润迅 */
	update sms_cust_cancel
	set com_id = 'STCM1'
	where substrb(gsm_no,1,7) in ('1380984');
	COMMIT;

	/* 东莞润迅 */
	update sms_cust_cancel
	set com_id = 'DGCM1'
	where substrb(gsm_no,1,7) in ('1380982');
	COMMIT;

	/* 东莞大道经济 */
	update sms_cust_cancel
	set com_id = 'DGDD1'
	where substrb(gsm_no,1,7) in ('1380926');
	COMMIT;

	/* 东莞大道通信 */
	update sms_cust_cancel
	set com_id = 'DGDD2'
	where substrb(gsm_no,1,7) in ('1380245');
	COMMIT;

	update sms_cust
	set com_id = 'CZYD1'
	where com_id = 'CZ';

	update sms_company
	set com_id = 'CZYD1'
	where com_id = 'CZ';
	commit;

	update sms_cust
	set com_id = 'DGYD1'
	where com_id = 'DG';

	update sms_company
	set com_id = 'DGYD1'
	where com_id = 'DG';
	commit;

	update sms_cust
	set com_id = 'HYYD1'
	where com_id = 'HY';

	update sms_company
	set com_id = 'HYYD1'
	where com_id = 'HY';
	commit;

	update sms_cust
	set com_id = 'HZYD1'
	where com_id = 'HZ';

	update sms_company
	set com_id = 'HZYD1'
	where com_id = 'HZ';
	commit;

	update sms_cust
	set com_id = 'JMYD1'
	where com_id = 'JM';

	update sms_company
	set com_id = 'JMYD1'
	where com_id = 'JM';
	commit;

	update sms_cust
	set com_id = 'JYYD1'
	where com_id = 'JY';

	update sms_company
	set com_id = 'JYYD1'
	where com_id = 'JY';
	commit;

	update sms_cust
	set com_id = 'MMYD1'
	where com_id = 'MM';

	update sms_company
	set com_id = 'MMYD1'
	where com_id = 'MM';
	commit;

	update sms_cust
	set com_id = 'MZYD1'
	where com_id = 'MZ';

	update sms_company
	set com_id = 'MZYD1'
	where com_id = 'MZ';
	commit;
--KEVIN+ 2000.11.24
	update sms_cust
	set com_id = 'STYD1'
	where substr(gsm_no,1,7) in
	(select gsm_no from sms_no_company where com_id = 'STYD1');

	update sms_company
	set com_id = 'STYD1'
	where com_id = 'ST';
	commit;

	update sms_cust
	set com_id = 'SWYD1'
	where com_id = 'SW';

	update sms_company
	set com_id = 'SWYD1'
	where com_id = 'SW';
	commit;

	update sms_cust
	set com_id = 'SZCM1'
	where com_id = 'CM';

	update sms_company
	set com_id = 'SZCM1'
	where com_id = 'CM';
	commit;

	update sms_cust
	set com_id = 'SZYD1'
	where com_id = 'YDJ';

	update sms_company
	set com_id = 'SZYD1'
	where com_id = 'YDJ';
	commit;

	update sms_cust
	set com_id = 'HKWB1'
	where com_id = 'WB';

	update sms_company
	set com_id = 'HKWB1'
	where com_id = 'WB';
	commit;

	update sms_cust
	set com_id = 'YJYD1'
	where com_id = 'YJ';

	update sms_company
	set com_id = 'YJYD1'
	where com_id = 'YJ';
	commit;

	update sms_cust
	set com_id = 'YFYD1'
	where com_id = 'YF';

	update sms_company
	set com_id = 'YFYD1'
	where com_id = 'YF';
	commit;

	update sms_cust
	set com_id = 'ZJYD1'
	where com_id = 'ZJ';

	update sms_company
	set com_id = 'ZJYD1'
	where com_id = 'ZJ';

	update sms_cust
	set com_id = 'ZQYD1'
	where com_id = 'ZQ';

	update sms_company
	set com_id = 'ZQYD1'
	where com_id = 'ZQ';
	commit;

	update sms_cust
	set com_id = 'ZSYD1'
	where com_id = 'ZS';

	update sms_company
	set com_id = 'ZSYD1'
	where com_id = 'ZS';
	commit;

	update sms_cust
	set com_id = 'ZHYD1'
	where com_id = 'ZH';

	update sms_company
	set com_id = 'ZHYD1'
	where com_id = 'ZH';
	commit;

	/* 深圳润迅 */
	update sms_cust
	set com_id = 'SZCM1'
	where substrb(gsm_no,1,7) in ('1380986','1380988','1380989','1390243','1390302');
	COMMIT;

	/* 深圳大道通信 */
	update sms_cust
	set com_id = 'SZDD2'
	where substrb(gsm_no,1,7) in ('1380257');
	COMMIT;

	/* 深圳大道经济 */
	update sms_cust
	set com_id = 'SZDD1'
	where substrb(gsm_no,1,7) in ('1380253','1380256');
	COMMIT;

	/* 深圳直通通信 */
 update sms_cust
	set com_id = 'SZZT1'
	where substrb(gsm_no,1,7) in ('1360269','1380258');
	COMMIT;

	/* 惠州润迅 */
	update sms_cust
	set com_id = 'HZCM1'
	where substrb(gsm_no,1,7) in ('1380983');
	COMMIT;

	/* 汕头润迅 */
	update sms_cust
	set com_id = 'STCM1'
	where substrb(gsm_no,1,7) in ('1380984');
	COMMIT;

	/* 东莞润迅 */
	update sms_cust
	set com_id = 'DGCM1'
	where substrb(gsm_no,1,7) in ('1380982');
	COMMIT;

	/* 东莞大道经济 */
	update sms_cust
	set com_id = 'DGDD1'
	where substrb(gsm_no,1,7) in ('1380926');
	COMMIT;

	/* 东莞大道通信 */
	update sms_cust
	set com_id = 'DGDD2'
	where substrb(gsm_no,1,7) in ('1380245');
	COMMIT;

 	SELECT to_date(ls_date,'yyyy.mm.dd') INTO ld_sysdate FROM DUAL;

	/* 客户量 */
  	DELETE FROM sms_stat_vol WHERE report_date = trunc(ld_sysdate);

  	INSERT INTO sms_stat_vol
 	SELECT   ld_sysdate,cu.com_id,co.descript,count(cu.gsm_no)
  	FROM     sms_cust cu, sms_company co
  	WHERE    cu.com_id=co.com_id and
				cu.open_date <= ld_sysdate+1
  	GROUP BY cu.com_id,co.descript;
	COMMIT;

	/* 新增量 */
	DELETE FROM sms_add_vol WHERE report_date = trunc(ld_sysdate);

  	INSERT INTO sms_add_vol
 	SELECT   ld_sysdate,cu.com_id,co.descript,count(cu.gsm_no)
  	FROM     sms_cust cu, sms_company co
  	WHERE    cu.com_id=co.com_id and
				(cu.open_date <= ld_sysdate+1 and
				cu.open_date >= ld_sysdate)
  	GROUP BY cu.com_id,co.descript;
	COMMIT;

	/* 净增量 */
	DELETE FROM sms_net_vol WHERE report_date = trunc(ld_sysdate);
	commit;

	OPEN c_net_vol;
	LOOP
	FETCH c_net_vol INTO ls_com_id,ls_descript;
	EXIT WHEN c_net_vol%NOTFOUND;

		SELECT NVL(sum(total),0) INTO ln_temp1
		FROM sms_stat_vol
		WHERE report_date = ld_sysdate and
				com_id = ls_com_id;

		SELECT NVL(sum(total),0) INTO ln_temp2
		FROM sms_stat_vol
		WHERE report_date = ld_sysdate-1 and
				com_id = ls_com_id;

  		INSERT INTO sms_net_vol
			(report_date,com_id,descript,total)
		VALUES (	ld_sysdate,ls_com_id,ls_descript,(ln_temp1-ln_temp2));
		COMMIT;

	END LOOP;
	CLOSE c_net_vol;

	/* 流失量 */
	DELETE FROM sms_lost_vol WHERE report_date = trunc(ld_sysdate);
	commit;

	OPEN c_lost_vol;
	LOOP
	FETCH c_lost_vol INTO ls_com_id,ls_descript;
	EXIT WHEN c_lost_vol%NOTFOUND;

		SELECT NVL(sum(total),0) INTO ln_temp3
		FROM sms_add_vol
		WHERE report_date = ld_sysdate and
				com_id = ls_com_id;

		SELECT NVL(sum(total),0) INTO ln_temp4
		FROM sms_net_vol
		WHERE report_date = ld_sysdate and
				com_id = ls_com_id;

  		INSERT INTO sms_lost_vol
			(report_date,com_id,descript,total)
		VALUES (	ld_sysdate,ls_com_id,ls_descript,(ln_temp3-ln_temp4));
		COMMIT;

	END LOOP;
	CLOSE c_lost_vol;

EXCEPTION WHEN OTHERS THEN
  ROLLBACK;
  return;
END;
/
