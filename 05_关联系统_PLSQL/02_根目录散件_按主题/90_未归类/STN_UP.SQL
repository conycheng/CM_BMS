-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
CREATE TABLE stn_upgrade(
	old_stn varchar2(4),
	new_stn varchar2(4),
	new_no_add varchar2(6),
	old_len number(7));
INSERT INTO stn_upgrade VALUES (
	'5526',
	'C',
	'4',
	5);
INSERT INTO stn_upgrade VALUES (
	'5517',
	'C',
	'82',
	4);
INSERT INTO stn_upgrade VALUES (
	'5513',
	'C',
	'83',
	4);
INSERT INTO stn_upgrade VALUES (
	'5524',
	'C',
	'84',
	4);
INSERT INTO stn_upgrade VALUES (
	'5514',
	'C',
	'85',
	4);
INSERT INTO stn_upgrade VALUES (
	'5515',
	'C',
	'86',
	4);
INSERT INTO stn_upgrade VALUES (
	'5516',
	'C',
	'87',
	4);
INSERT INTO stn_upgrade VALUES (
	'5506',
	'C',
	'52',
	4);
INSERT INTO stn_upgrade VALUES (
	'5507',
	'C',
	'53',
	4);
INSERT INTO stn_upgrade VALUES (
	'5508',
	'C',
	'54',
	4);
INSERT INTO stn_upgrade VALUES (
	'5509',
	'C',
	'55',
	4);
INSERT INTO stn_upgrade VALUES (
	'5511',
	'C',
	'56',
	4);
INSERT INTO stn_upgrade VALUES (
	'5519',
	'C',
	'57',
	4);
INSERT INTO stn_upgrade VALUES (
	'5528',
	'C',
	'58',
	4);
INSERT INTO stn_upgrade VALUES (
	'5531',
	'C',
	'59',
	4);
INSERT INTO stn_upgrade VALUES (
	'5503',
	'E',
	'2',
	5);
INSERT INTO stn_upgrade VALUES (
	'5533',
	'E',
	'4',
	5);
INSERT INTO stn_upgrade VALUES (
	'5510',
	'E',
	'6',
	5);
INSERT INTO stn_upgrade VALUES (
	'5518',
	'E',
	'8',
	5);
INSERT INTO stn_upgrade VALUES (
	'5501',
	'C',
	'0',
	5);
commit;
