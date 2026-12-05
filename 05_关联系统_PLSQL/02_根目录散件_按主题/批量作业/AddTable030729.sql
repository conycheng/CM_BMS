-- Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved.
# MySQL-Front Dump 2.2
#
# Host: localhost   Database: test
#--------------------------------------------------------
# Server version 4.0.4-beta-max-nt
#
# Table structure for table 'config'
#
DROP TABLE IF EXISTS CONFIG;
CREATE TABLE `CONFIG` (
  `DEST_NO` varchar(10) NOT NULL default '0',
  `GAME_CODE` varchar(4) NOT NULL default '0',
  `FEE_TYPE` varchar(4) NOT NULL default '0',
  `FEE_CODE` varchar(10) NOT NULL default '0',
  `SERVICE_ID` varchar(10) NOT NULL default '0',
  `PIC_FEE_TYPE` varchar(4) default '0',
  `PIC_FEE_CODE` varchar(10) default '0'
) TYPE=MyISAM;