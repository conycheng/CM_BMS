/* Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved. */
/*
	BTServer.C	Bank Transaction Server
	Created: 	Pony Ma	98.07.24
	History:
*/

#include <stdio.h>
#include <rpc/rpc.h>
#include "bt.h"

bt_reply * btproc_1(char *s)
{
	static bt_reply reply;
	strcpy(reply.message, "RPC Server at Digital Unix!");
	return &reply;
}
