/* Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved. */
#include "stdafx.h"
#ifndef _DAEMON_H
#define _DAEMON_H 1
extern int daemon_flag;
void sighup(int sig)
{
	char buff[100];
	memset(buff,0,100);
	if (sig=SIGHUP)
		strcpy(buff,"Receive SIGHUP signal");
	else
		sprintf(buff,"Receive %d signal",sig);
	PRINT(buff);
	return ;
}
int go_daemon(char *pname,void (*sig)(int))
{
	int i=0;
	if (fork()!=0)
		exit(0);
	setsid();
	if (sig==NULL)
		signal(SIGHUP,SIG_IGN);
	else
		signal(SIGHUP,sig);
	if (fork()!=0)
		exit(1);
	daemon_flag=1;
	chdir("./");
	/*umask(0);*/
	for (;i<64;i++)
		close(i);
	PRINT(pname);
	return 1;
}	
#endif
