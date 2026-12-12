/* Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved. */
#ifndef _COMMON_H
#define _COMMON_H 1
/*type header */
#ifndef _UNISTD_H
#include <unistd.h>
#endif
#ifndef _SYS_TYPES_H
#include <sys/types.h>
#endif
/*signal header */
#ifndef _SIGNAL_H
#include <signal.h>
#endif
/*select header*/
#ifndef _SYS_SELECT_H
#include <sys/select.h>
#endif
/*socket header*/
#ifndef _SYS_SOCKET_H
#include <sys/socket.h>
#endif
#ifndef _NETINET_IN_H
#include <netinet/in.h>
#endif
#ifndef _NETDB_H
#include <netdb.h>
#endif
/*sysctl header*/
#ifndef _SYS_SYSCTL_H
/*#include <sys/sysctl.h>*/
#endif
/*syslog header*/
#ifndef _SYS_SYSLOG_H
#include <sys/syslog.h>
#endif
/*syscall header*/
#ifndef _SYS_SYSCALL_H
#include <sys/syscall.h>
#endif
/*io contrl header*/
#ifndef _SYS_IOCTL_H
#include <sys/ioctl.h>
#endif
#ifndef _SYS_FCNTL_H
#include <sys/fcntl.h>
#endif
/*inet header*/
#ifndef _ARPA_INET_H
#include <arpa/inet.h>
#endif
/*tcp header*/
#ifndef _NETINET_TCP_H
#include <netinet/tcp.h>
#endif
/*stdio and stdlib header*/
#ifndef _STDIO_H
#include <stdio.h>
#endif
#ifndef _STDLIB_H
#include <stdlib.h>
#endif
/*time header*/
#ifndef _SYS_TIME_H
#include <sys/time.h>
#endif
/*string operator header*/
#ifndef _STRING_H
#include <string.h>
#endif
/*error header*/
#ifndef _ERROR_H
/*#include <error.h>*/
#endif
#ifndef _ERRNO_H
#include <errno.h>
#endif
#ifndef _PTHREAD_H
#include <pthread.h>
#endif
/*#ifdef _PTHREAD_H*/
extern pthread_mutex_t glo_mutex=PTHREAD_MUTEX_INITIALIZER;
extern pthread_mutex_t glo_mutex_write_file=PTHREAD_MUTEX_INITIALIZER;
extern pthread_mutex_t sock_mutex=PTHREAD_MUTEX_INITIALIZER;
/*pthread_mutex_t buf_mutex=PTHREAD_MUTEX_INITIALIZER;*/
/*#endif*/
#ifndef FAILURE
#define FAILURE (-1)
#endif
#ifndef SUCCESS
#define SUCCESS (0)
#endif
#ifndef daeon_flag
int daemon_flag=0;
#endif
char glo_error[1024]={0,};
int glo_errno=0;
#define LOCK pthread_mutex_lock(&glo_mutex)
#define UNLOCK pthread_mutex_unlock(&glo_mutex)
#define LOCKF pthread_mutex_lock(&glo_mutex_write_file)
#define UNLOCKF pthread_mutex_unlock(&glo_mutex_write_file)
#define LOCKS pthread_mutex_lock(&sock_mutex)
#define UNLOCKS pthread_mutex_unlock(&sock_mutex)
#endif
