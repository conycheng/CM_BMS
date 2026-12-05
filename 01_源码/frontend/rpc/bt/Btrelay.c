/* Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved. */
/* 
	BTRelay.C  	Bank Transaction Relay as RPC client 
	Created by: 	Pony Ma 98.07.24
	History: 	
*/

#include <stdio.h>
#include <rpc/rpc.h>
#include "bt.h"

extern int errno;

void main(int argc, char **argv)
{
	CLIENT *clhd1;
	char *server, *sp;
	bt_reply *reply;
	
	if (argc != 3) {
		fprintf(stderr, "usage: %s host string\n", argv[0]);
		exit(1);
	}
	server = argv[1];
	sp = argv[2];

	clhd1 = clnt_create(server, BTPROG, BTVER, "udp");
	if (clhd1 == NULL) {
		clnt_pcreateerror(server);
		exit(1);
	}
	printf("client ahndle with udp created\n");

	/* Do actual RPC call */
	printf("Calling host '%s' with input string '%s'\n", server, sp);
	if ((reply = btproc_1(&sp, clhd1)) == NULL) {
		clnt_perror(clhd1, server);
		exit(1);
	}
	printf("Reply:'%s'\n", reply->message);
}

