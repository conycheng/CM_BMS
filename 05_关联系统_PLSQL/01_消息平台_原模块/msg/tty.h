/* Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved. */
#include "stdafx.h"

#include <termios.h>

#ifndef _TTY_H

#define _TTY_H

extern char glo_error[1024];

extern int glo_errno;

int Open_tty(char *com);

int Close_tty(int fd);

int Send_tty(int fd,char *msg,int len);

int Recv_tty(int fd,char *msg,int len);

/*

Open serial port,for example open com0 port.

Return value:<0 failure,or success

*/

int Open_tty(char *com/*serial port name*/)

{

	int fd=0;

	char tty[80];

	memset(tty,0,80);

	strncpy(tty,"/dev/",5);

	if (!com)

		strcat(tty,"ttyS1");

	else

		strcat(tty,com);

	fd=open(tty,O_RDWR);

	if (fd<0){

		LOCK;

		glo_errno=127;

		strcpy(glo_error,"[Open_tty]:Open ");

		strcat(glo_error,tty);

		strcat(glo_error," failed");

		UNLOCK;

/*		Logfile(glo_error,"logfile");*/

		return (FAILURE);

	}

	return fd;

}

void SetAttr(int fd,struct termios *ts)

{

	tcsetattr(fd,TCSANOW,ts);

}

void GetAttr(int fd,struct termios *ts)

{

	tcgetattr(fd,ts);

}

int Close_tty(int fd)

{

	close(fd);

	return 0;

}

int Send_tty(int fd,char *msg,int len)

{

	int length=0;

	if (fd<0){

		LOCK;

		glo_errno=127;

		strcpy(glo_error,"[Send_tty]:Invalidate file description");

		UNLOCK;

/*		Logfile(glo_error,"logfile");*/

		return (FAILURE);

	}

	if (!msg){

		LOCK;

		glo_errno=127;

		strcpy(glo_error,"[Send_tty]:content is null");

		UNLOCK;

/*		Logfile(glo_error,"logfile");*/

		return (FAILURE);

	}

	if (strlen(msg)<len){

		LOCK;

		glo_errno=127;

		strcpy(glo_error,"[Send_tty]:Parameter len is larger but msg length is short");

		UNLOCK;

/*		Logfile(glo_error,"logfile");*/

		return (FAILURE);

	}

	length=write(fd,msg,len);

	if (length<0){

		LOCK;

		glo_errno=-127;

		strcpy(glo_error,"[Send_tty]:Call write failed");

		UNLOCK;

/*		Logfile(glo_error,"logfile");*/

		return (FAILURE);

	}

	return length;

}

int Recv_tty(int fd,char *msg,int len)

{

	int length=0;

	if (fd<0){

		LOCK;

		glo_errno=127;

		strcpy(glo_error,"[Recv_tty]:Invalidate file description");

		UNLOCK;

/*		Logfile(glo_error,"logfile");*/

		return (FAILURE);

	}

	if (msg==NULL){

		LOCK;

		glo_errno=127;

		strcpy(glo_error,"[Recv_tty]:Msg is null");

		UNLOCK;

/*		Logfile(glo_error,"logfile");*/

		return (FAILURE);

	}

	length=read(fd,msg,len);

	if (length<0){

		LOCK;

		glo_errno=127;

		strcpy(glo_error,"[Recv_tty]:Call read failed");

		UNLOCK;

/*		Logfile(glo_error,"logfile");*/

		return (FAILURE);

	}

	return length;

}

#endif

