/* Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved. */
const	LENGTH=1024;
struct bt_reply {
	char message[LENGTH];
};

program BTPROG {
	version BTVER {
		bt_reply BTPROC(string)=1;
	}=1;
}=0x45000000;

