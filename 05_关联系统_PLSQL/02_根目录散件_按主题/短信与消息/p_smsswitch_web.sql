-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE TABLE p_smsswitch_web (
	sid char(10),
	vsp_id char(10),
	sourceno char(21),
	targetno char(21),
	sendcontent char(4000),
	smscenterid char(10),
	data_type char(12),
	ifencode char(1),
	service_id char(10),
	mobile_vendor char(23),
	mobile_model char(16),
	servicetype char(20),
	encodetype char(2),
	feeno char(21),
	feetype char(10),
	feevalue float,
	moflag char(1),
	sendflag char(1),
	intime datetime,
	fee_user_type char(1),
	delivery float,
	tp_pid float,
	tp_udhi float);
INSERT INTO p_smsswitch_web VALUES (
	'1412791',	sid_seq.nextval
	'CMIMS',	正式系统填CMIMS，测试系统请写DEVP
	'09580606',	接入号
	'13903026655',	目标号
	'工作结束!
结果:
关系0(-0)
金钱690(+200)
健康49(-1)
1.继续', 发送内容
	'09580606',	同接入号
	'0',
	'0',
	NULL,
	'0',
	NULL,
	'GDAI',		运营商业务代码
	'2',
	'13903026655',  费用号码，目前同目标号
	'03',		费用代码，01免费，02按条，03包月
	600,		费用，600表示6元
	'0',
	'N',
	syadate,
	'0',
	0,
	0,
	0);

//select * from m_action_log where gsm_no = '13126420410';
//delete from m_action_LOG where gsm_no = '13126420410';
//commit ;
//DELETE FROM M_ACTION_SEND;
//
//COMMIT ;
//
//INSERT INTO M_ACTION_SEND VALUES (
//	'13126420410',
//	'SCHOOL',
//	'SCHOOL',
//	'8018',
//	SYSDATE,
//	'A',
//	NULL);
//
//COMMIT ;
//
INSERT INTO p_smsswitch VALUES (
	'964498',
	'cmims',
	'8018',
	'13126420410',
	'本周双休日，我们让您的孩子给您带了一封信，请您注意查看！谢谢！',
	'8018',
	'0',
	'0',
	NULL,
	NULL,
	NULL,
	'SCHOOL',
	'2',
	NULL,
	'03',
	500,
	'2',
	'N',
	SYSDATE,
	'0',
	0,
	NULL,
	NULL);

COMMIT ;
