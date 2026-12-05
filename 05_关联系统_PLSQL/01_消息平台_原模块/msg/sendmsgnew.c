/* Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved. */
/*
  this program is used by InfoMessenger.
  su.mengping 2001-11-25
*/

#define WEBADMIN        "webmaster@china-motion.com"
#define MAX_MSG_LEN 220

#define MYSQL_USER      "ips"
#define MYSQL_PASSWD    "CmIpsSys"
#define MYSQL_HOST      "dbserver"
#define MYSQL_DB        "ips"

//mpsky 2001-10-24
#define	CMIS_PORT_OUT 9910

#define HNAMELEN  64
#define NSTRS 3

#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <time.h>

#include "wp.h"

#include "mysql.h"
#include "cgi.h"
#include "sock_tools.h"

int send_gateway(char *outmsg, int flags);

int main()
{
   llist entries;
   char *stnid, *pageno, *pagertype, *mobileno, *title, *content, *backurl;
   char *passwd , *userid,*sdate;
   FILE *fp_log;
   char outmsg[4096];
   int  i, result;
   time_t mytime;

   read_cgi_input(&entries);

   stnid     = cgi_val(entries, "stnid");
   pageno    = cgi_val(entries, "pageno");
   pagertype = cgi_val(entries, "pagertype");
   passwd    = cgi_val(entries, "passwd");
   userid    = __SET_AT_DEPLOY__;
   mobileno  = cgi_val(entries, "mobileno");
   title     = cgi_val(entries, "title");
   sdate     = cgi_val(entries, "sdate");
   content   = cgi_val(entries, "content");
   backurl   = cgi_val(entries, "backurl");
   
   print_title();
   printf("imstart");

   memset(outmsg,0x0,sizeof(outmsg));
   if (strcmp(stnid, "") != 0 && strcmp(pageno,"") != 0) {
      sprintf(outmsg, "webc#%s#%s#%s#%s-%s##%s", userid,passwd,"P",stnid, pageno,content);
      result = send_gateway(outmsg, 0);
   }
   else if (strcmp(mobileno,"") != 0) {
      sprintf(outmsg,"webc#%s#%s#%s#%s#%s#%s",userid,passwd,"M",mobileno,sdate,content);
      result = send_gateway(outmsg, 0);
   }
  
  printf("imend");  
  print_foot();
  list_clear(&entries);
}

int send_gateway(char *outmsg, int flags)
{
   char c;
   char hostname[HNAMELEN];
   FILE *fp;
   register int k ,s;
   struct hostent  *hp;
   struct in_addr  *addr;
   struct sockaddr_in  sin;
   int  port=-1;
   char input_str[4096],recv_str[200],ret_str[100];
   
   int nLength;
   
   memset(input_str,0x0,sizeof(input_str));
   memset(recv_str,0x0,sizeof(recv_str));
   memset(ret_str,0x0,sizeof(ret_str));

   sprintf(input_str,"%s\n",outmsg);
   sprintf(hostname,"%s","cmis");
	
   //{mpsky 2001-10-24
   if  (( hp=gethostbyname("cmis")) == NULL) {
	fprintf(stderr,"%s:unknown host.\n","cmis");
	exit(1);
   }
   addr = (struct in_addr *)*hp->h_addr_list; 
   if ( addr==NULL ) {
	fprintf(stderr,"Invalid network address!\n");
	exit(1);
   }

   sin.sin_family = AF_INET;
   sin.sin_port = htons(CMIS_PORT_OUT);
   sin.sin_addr.s_addr = addr->s_addr;
   
   if  (( s=socket(AF_INET,SOCK_STREAM,0)) < 0) {
	perror("client:socket");
	exit(1);
   }

   if (connect(s,(struct sockaddr *)&sin,sizeof(sin)) < 0) {
	perror("clinet:connect __SET_AT_DEPLOY__;
	exit(1);
   }
   
   send(s,input_str,strlen(input_str),0);
   
   memset(recv_str,0x0,sizeof(recv_str));
   nLength=read(s,recv_str,100);
   if (nLength>0)
   {
   recv_str[nLength]='\0';
   sscanf(recv_str,"%s",recv_str);
   strncpy(ret_str,&recv_str[strlen(recv_str)-2],2);
   
   if(!strcmp(ret_str,"00")) printf("0");
     else  printf("%s",ret_str);
     
   if (flags==0) printf(",");
   }
   //}mpsky 2001-10-24
   
   close(s);
   return 0;
}
