/* Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved. */
#include "stdafx.h" 
#include "heartbeat.h"
#include "daemon.h"
#ifndef _MSOCKET_H
#define _MSOCKET_H
extern char glo_error[1024];
extern int glo_errno;
extern pthread_mutex_t glo_mutex;
extern pthread_mutex_t glo_mutex_write_file;
extern pthread_mutex_t sock_mutex;
struct in_addr Htonl(const char *domain,char *strerror,int len);
char * Inet_ntoa(struct in_addr inp,char *host,int len);
int ClearError()
{	
	LOCK;
        memset(glo_error,0,1024);
	UNLOCK;
        return (SUCCESS);
}
int Validate(int socks)
{
	ClearError();
        if (socks<=0){
		LOCK;
                strcpy(glo_error,"[Validate]:Invalidate Socket!!");
		glo_errno=126;
		UNLOCK;
                return (FAILURE);
        }
	return (SUCCESS);
}
char * GetErrorString()
{
	return (char *)glo_error;
}
int GetErrorNo()
{
	return (glo_errno);
}
int Create(int af,int type,int protocol)
{
	int sock=-1;
	ClearError();
	sock=socket(af,type,protocol);
	if (sock<=0){
		LOCK;
		sprintf(glo_error,"[Create]:%s",strerror(errno));
		glo_errno=errno;
		UNLOCK;
		return (FAILURE);
	}
	return sock;
}
int Connect(int sock,char *ip,unsigned short port,int family)		
{
	struct sockaddr_in sin;
	char tmperr[100];
	int result;
	if (Validate(sock)!=(SUCCESS))	
		return (FAILURE);
	memset(tmperr,0,100);
	bzero(&sin,sizeof(sin));
	sin.sin_addr=Htonl(ip,tmperr,100);
	if (sin.sin_addr.s_addr==0){
		LOCK;
		strcpy(glo_error,tmperr);
		glo_errno=126;
		UNLOCK;
		return (FAILURE);
	}
	sin.sin_port=htons(port);
	sin.sin_family=family;
	result=connect(sock,(struct sockaddr *)&sin,sizeof(sin));
	if (result!=0){
		LOCK;
		sprintf(glo_error,"[Connect]:%s",strerror(errno));
		glo_errno=errno;
		UNLOCK;
		return (FAILURE);
	}
	else
		return (SUCCESS);
}
int Send(int socks,char *buff,int len,int flag)
{
	int count,length;
	count=length=0;
	if (Validate(socks)!=(SUCCESS))
                return (FAILURE);	
	while(1){
		length=send(socks,buff+count,len-count,flag);
		if (length<=0){
			LOCK;
			sprintf(glo_error,"[Send]:%s",strerror(errno));
			glo_errno=errno;
			UNLOCK;
			return (FAILURE);
		}
		count=count+length;
		if (length==len)
			break;
	}
	if (count<len &&count >0){
		LOCK;
		sprintf(glo_error,"[Send]:Send %d bytes success but have %d bytes failed",count,len-count);
		glo_errno=126;
		UNLOCK;
		return (FAILURE);
	}
	if (count==len && len>0)
		return len;
}
int Recv(int socks,char *buff,int len,int flag)
{
	int count,length;
	count=length=0;
        if (Validate(socks)!=(SUCCESS))
                return (FAILURE);
	length=recv(socks,buff,len,flag);
	if (length<0){
		LOCK;
		sprintf(glo_error,"[Recv]:%s",strerror(errno));
		glo_errno=errno;
		UNLOCK;
		return (FAILURE);
	}
	return length;
}
int Shutdown(int socks,int closeway)
{
        if (Validate(socks)!=(SUCCESS))
                return (FAILURE);
	if (shutdown(socks,closeway)!=0){
		LOCK;
		sprintf(glo_error,"[Shutdown]:%s",strerror(errno));
		glo_errno=errno;
		UNLOCK;
		return (FAILURE);
	}
	return (SUCCESS);
}
int Close(int socks)
{
        if (Validate(socks)!=(SUCCESS))
                return (FAILURE);
	close(socks);
	return (SUCCESS);
}
int Bind(int sock,char *ip,unsigned short port,int family)
{
	struct sockaddr_in sin;
	char tmperr[100];
	if (Validate(sock)!=(SUCCESS))
		return (FAILURE);
        memset(tmperr,0,100);
        bzero(&sin,sizeof(sin));
        sin.sin_addr=Htonl(ip,tmperr,100);
        if (sin.sin_addr.s_addr==0){
		LOCK;
                strcpy(glo_error,tmperr);
		glo_errno=126;
		UNLOCK;
                return (FAILURE);
        }
        sin.sin_port=htons(port);
        sin.sin_family=family;
	if (bind(sock,(struct sockaddr *)&sin,sizeof(sin))<0){
		LOCK;
		sprintf(glo_error,"[Bind]:%s",strerror(errno));
		glo_errno=errno;
		UNLOCK;
		return (FAILURE);
	}
	return (SUCCESS);
}
int Listen(int sock,int backlog)
{
	if (Validate(sock)!=(SUCCESS))
		return (FAILURE);
	if (listen(sock,backlog)!=0){
		LOCK;
		sprintf(glo_error,"[Listen]:%s",strerror(errno));
		glo_errno=errno;
		UNLOCK;
		return (FAILURE);
	}
	return (SUCCESS);
}
int Accept(int sock,char *ip,unsigned short *port)
{
	struct sockaddr_in sin;
	int len,tmpsock;
	if (Validate(sock)!=(SUCCESS))
        	return (FAILURE);	
        len=sizeof(sin);
	tmpsock=accept(sock,(struct sockaddr *)&sin,&len);/*(socklen_t *)&len);*/
	if (tmpsock<=0){
		LOCK;
		sprintf(glo_error,"[Accept]:%s",strerror(errno));
		glo_errno=errno;
		UNLOCK;
		return (FAILURE);
	}
	Inet_ntoa(sin.sin_addr,ip,20);
	*port=ntohs(sin.sin_port);
	return tmpsock;
}
int Recvfrom(int socks,char *buff,int len,int flag,char *ip,unsigned short *port)
{
	struct sockaddr_in sin;
	int lens,count;
	if (Validate(socks)!=(SUCCESS))
		return (FAILURE);
        lens=sizeof(sin);
	count=recvfrom(socks,buff,len,flag,(struct sockaddr *)&sin,&lens);/*(socklen_t *)&lens);*/
	if (count<0){
		LOCK;
		sprintf(glo_error,"[Recvfrom]:%s",strerror(errno));
		glo_errno=errno;
		UNLOCK;
		return (FAILURE);
	}
	Inet_ntoa(sin.sin_addr,ip,20);
	*port=ntohs(sin.sin_port);
	return count;
}
int Sendto(int socks,char *buff,int len,int flag,char *ip,unsigned short port,int family)
{
	struct sockaddr_in sin;
	char tmperr[100];
	int sinlen,count;
	if (Validate(socks)!=(SUCCESS))
		return (FAILURE);
        memset(tmperr,0,100);
        bzero(&sin,sizeof(sin));
        sin.sin_addr=Htonl(ip,tmperr,100);
        if (sin.sin_addr.s_addr==0){
		LOCK;
                strcpy(glo_error,tmperr);
		glo_errno=126;
		UNLOCK;
                return (FAILURE);
        }
        sin.sin_port=htons(port);
        sin.sin_family=family;
	sinlen=sizeof(sin);
	count=sendto(socks,buff,len,flag,(struct sockaddr *)&sin,sinlen);
	if (count<=0){
		LOCK;
		sprintf(glo_error,"[Sendto]:%s",strerror(errno));
		glo_errno=errno;;
		UNLOCK;
		return (FAILURE);
	}
	return count;
}
int SetSocketOpt(int socks,int level,int optname,void *optval,int len)
{
	int result;
	if (Validate(socks)!=(SUCCESS))
		return (FAILURE);
	result=0;
	switch(level){
		case SOL_SOCKET:
			switch(optname){
				case SO_LINGER:
					result=setsockopt(socks,level,optname,(struct linger *)optval,len);
					break;
				case SO_RCVTIMEO:
				case SO_SNDTIMEO:
					result=setsockopt(socks,level,optname,(struct timeval *)optval,len);
					break;
				case SO_BROADCAST:
				case SO_DEBUG:
				case SO_DONTROUTE:
				case SO_KEEPALIVE:
				case SO_OOBINLINE:
				case SO_RCVBUF:
				case SO_SNDBUF:
				case SO_RCVLOWAT:
				case SO_SNDLOWAT:
				case SO_REUSEADDR:
#ifdef SO_REUSEPORT
				case SO_REUSEPORT:
#endif
				/*case SO_USELOOPBACK:*/
					result=setsockopt(socks,level,optname,(int *)optval,len);
					break;
				default:
					LOCK;
					sprintf(glo_error,"[SetSocketOpt]:Invalidate %d option name!!",optname);
					glo_errno=126;
					UNLOCK;
					return (FAILURE);
			}
		case IPPROTO_TCP:
			switch(optname){
				/*case TCP_KEEPALIVE:
				//case TCP_MAXRT:*/
				case TCP_MAXSEG:
				case TCP_NODELAY:
				/*case TCP_STDURG:*/
					result=setsockopt(socks,level,optname,(int *)optval,len);
					break;
				default:
					LOCK;
					sprintf(glo_error,"[SetSocketOpt]:Invalidate %d option name",optname);
					glo_errno=126;
					UNLOCK;
					result=(FAILURE);
					return (result);
			}
		case IPPROTO_IP:
			switch(optname){
				case IP_MULTICAST_IF:
					result=setsockopt(socks,level,optname,(struct in_addr *)optval,len);
				break;
				case IP_MULTICAST_TTL:
				case IP_MULTICAST_LOOP:
					result=setsockopt(socks,level,optname,(unsigned char *)optval,len);
					break;
				case IP_ADD_MEMBERSHIP:
				case IP_DROP_MEMBERSHIP:
					result=setsockopt(socks,level,optname,(struct ip_mreq *)optval,len);
					break;
				case IP_HDRINCL:
				/*case IP_RECVDSTADDR:
				//case IP_RECVIF:*/
				case IP_TOS:
				case IP_TTL:
					result=setsockopt(socks,level,optname,(int *)optval,len);
					break;
				case IP_OPTIONS:
					result=setsockopt(socks,level,optname,(unsigned char *)optval,len);
					break;
				default:
					result=(FAILURE);
					LOCK;
					sprintf(glo_error,"[SetSocketOpt]:Invalidate %d option name",optname);
					glo_errno=126;
					UNLOCK;
					return (result);
				}
		default:
			LOCK;
			sprintf(glo_error,"[SetSocketOpt]:Invalidate %d level",level);
			glo_errno=126;
			UNLOCK;
			result=(FAILURE);
			return (result);
	}
	if (result==0)
		return result;
	LOCK;
	sprintf(glo_error,"[SetSocketOpt]:%s",strerror(errno));
	glo_errno=errno;
	UNLOCK;
	return (FAILURE);
}
#ifdef __cplusplus
int Select(int maxfd,fd_set *rset,fd_set *wset,fd_set *eset,struct timeval *timeout)
{
	return select(maxfd,rset,wset,eset,timeout);
}
#endif
int Select(int maxfd,fd_set *rset,fd_set *wset,fd_set *eset,int sec)
{
	struct timeval tv;
	if (sec<0)
		return (select(maxfd,rset,wset,eset,(struct timeval*)NULL));
	tv.tv_sec=sec;
	tv.tv_usec=0;
	return select(maxfd,rset,wset,eset,&tv);
}
int SetOutTime(int socks,int sec,int usec,int flags)
{
	struct timeval tv;
	int IsSend;
	if (Validate(socks)!=(SUCCESS))
		return (FAILURE);
	IsSend=-1;
#ifdef __cplusplus
	tv.tv_sec=sec<0?0:sec;
	tv.tv_usec=usec<0?0:usec;
#else
	if (sec<0)
		tv.tv_sec=0;
	else
		tv.tv_sec=sec;
	if (usec<0)
		tv.tv_usec=0;
	else
		tv.tv_usec=usec;
#endif
	if (flags==0)
		IsSend=SO_SNDTIMEO;
	else 
		IsSend=SO_RCVTIMEO;
	return SetSocketOpt(socks,SOL_SOCKET,IsSend,(void *)&tv,sizeof(tv));	
}
struct in_addr Htonl(const char *domain,char *strerror,int len)
{
	struct hostent *host;
	struct in_addr inp;
	int i;
	h_errno=0;
	i=-1;
	if (domain==NULL){
		LOCK;
		glo_errno=126;/*Inval domain*/
		UNLOCK;
		inp.s_addr=0ul;
		return inp;
	}
	if ((i=inet_aton(domain,&inp))!=0)
		return inp;
	host=gethostbyname(domain);
	if (host==NULL){
		LOCK;
		sprintf(glo_error,"[Htonl]:%s",hstrerror(h_errno));
		glo_errno=h_errno;
		if (strerror!=NULL){
			if (strlen(glo_error)<len)
				strcpy(strerror,glo_error);
			else{
				strncpy(strerror,glo_error,len-1);
			}
		}
		UNLOCK;

	}
	else{
		inp=*(struct in_addr *)host->h_addr;
		return inp;
	}
	inp.s_addr=0ul;
	return inp;
}
char * Inet_ntoa(struct in_addr inp,char *host,int len)
{
	strcpy(host,inet_ntoa(inp));
	return host;
}
#endif
