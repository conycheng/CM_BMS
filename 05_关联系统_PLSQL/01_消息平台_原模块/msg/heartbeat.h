/* Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved. */
#include "stdafx.h"
#ifndef _HEARTBEAT_H
#define _HEARTBEAT_H 1
static int count;
static int nsec;
static int sock;
static int maxcount;
void sig_urg(int sigurg)
{
	char buf[2];
	buf[0]=buf[1]='\0';
	if (sock<=0){
		PRINT("Invalide socket");
		return;
	}
	if (recv(sock,buf,1,MSG_OOB)<0){
		if (errno!=EWOULDBLOCK)
			PRINT("Found outbanding data but Recv failed");
	}
	count=0;
	return ;
}
void csig_alarm(int sigalarm)
{
	if (++count>maxcount){
		PRINT("Server is unreachable");
		return;
	}
	send(sock,"T",1,MSG_OOB);
	alarm(nsec);
	return ;
}
void ssig_alarm(int sigalarm)
{
	if (++count>maxcount){
		PRINT("Client is unreachable");
		return;
	}
	send(sock,"S",1,MSG_OOB);
	alarm(nsec);
	return ;
}
#endif
