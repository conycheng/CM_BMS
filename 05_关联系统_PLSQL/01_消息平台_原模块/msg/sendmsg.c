/* Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved. */
/*
  this program is used by CMIS system.
*/


#define WEBADMIN        "webmaster@china-motion.com"
#define MAX_MSG_LEN 220

#define MYSQL_USER      "ips"
#define MYSQL_PASSWD    "CmIpsSys"
#define MYSQL_HOST      "dbserver"
#define MYSQL_DB        "ips"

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

int connected = 1;

int send_gateway(char *outmsg);
int my_atoport(char *,char *);
struct in_addr *my_atoaddr(char *);

void NullForm()
{
/*   html_header();
   html_begin("表格资料不全");
   h1("资料不全");
*/
   print_title();
   printf("<p>您送出的表格资料不全，请按返回(Back)键重新填写");
   printf("<p>如果有任何疑问，可以联系 <a href='mailto:%s'><i>%s</i></a>", WEBADMIN,WEBADMIN);
   printf("<p>You have sent an empty form.  Please go back and fill out");
   printf("<p>the form properly, or email <a href='mailto:%s'><i>%s</i></a>", WEBADMIN,WEBADMIN);
   printf("<p>if you are having difficulty.");
   printf("<!-- Written by George xu. -->");
printf("<p> </p>");
print_foot();
//   html_end();
}

void SuccForm()
{
/*   html_header();
   html_begin("表格资料不全");
   h1("资料不全");
*/
   //print_title();
   h1("<center>你的信息已成功发送!");
   //printf("<p>您送出的表格资料不全，请按返回(Back)键重新填写");
   printf("<p>如果有任何疑问，可以联系 <a href='mailto:%s'><i>%s</i></a>", WEBADMIN,WEBADMIN);
   printf("<p>Your message have sent successful!");
   printf("<p>If you have any question ,you can mail <a href='mailto:%s'><i>%s</i></a>", WEBADMIN,WEBADMIN);
   printf("<!-- Written by George xu. -->");
printf("<p> </p>");
//print_foot();
//   html_end();
}

int main()
{
   llist entries;
   char *stnid, *pageno, *pagertype, *mobileno, *title, *content, *backurl;
   char *passwd , *userid,*sdate;
   FILE *fp_log;
   char outmsg[1024];
   int  i, result;
   time_t mytime;

   read_cgi_input(&entries);

   /* if (strcmp(cgi_val(entries, "stnid"), "null")   == 0 ||
       strcmp(cgi_val(entries, "pageno"), "")      == 0 ||
       strcmp(cgi_val(entries, "pagertype"), "")   == 0 ||
  //     (strcmp(cgi_val(entries, "mobileno"), "")  == 0 &&
   //     strcmp(cgi_val(entries, "pagertype"), "C") == 0) ||
       strcmp(cgi_val(entries, "title"), "")       == 0 || 
       strcmp(cgi_val(entries, "content"), "")         == 0) {
      NullForm();
      exit(0);
   } */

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
/* 
   html_header();
   printf("<HEAD><TITLE>润迅 Web Paging</TITLE>\n");
   if (strlen(backurl) > 0)  
      printf("<META HTTP-EQUIV=Refresh CONTENT=3;URL=%s></HEAD>", backurl);
   printf("<BODY bgcolor=#F0F8FF>");
*/
print_title();
   //printf("<META HTTP-EQUIV=Refresh CONTENT=3;URL=%s></HEAD>", backurl);

  memset(outmsg,0x0,sizeof(outmsg));
   if (strcmp(stnid, "") != 0 && strcmp(pageno,"") != 0) {
   	  sprintf(outmsg, "webc#%s#%s#%s#%s-%s#%s#%s", userid,passwd,"P",stnid, pageno,sdate,content);
   } 

   if (strcmp(mobileno,"") != 0) {
   	  sprintf(outmsg,"webc#%s#%s#%s#%s#%s#%s",userid,passwd,"M",mobileno,sdate,content);
   }
printf("%s<p><p><hr>",outmsg); 
  result = send_gateway(outmsg);

  SuccForm();
  /* if (1) {
     h1("<center>恭喜！已经成功呼出!");
     printf("<p>Your message sent successful!");
     if (pagertype[0] == 'C') printf("<p>中文机: ");
     else {
	if(strcmp(stnid,"gsm") != 0 )
		printf("<p>数字机: ");
        else
	  	printf("<p>英文机: ");
     }	
     printf("%s<p><p><hr>", content);
  } */

  printf("<p>谢谢您使用本系统! 请稍候，系统将自动返回...");
  printf("<p>Thank you! Hold on please, I will auto back...");
  printf("<p><a href=%s>返回网页传呼(Back)</a></center>", backurl);

  //html_end();
  print_foot();
  list_clear(&entries);

  // Loging
  if ((fp_log = fopen("/tmp/short_message.log", "a+")) == NULL) {
     printf("Open log file fail!");
     return -1;
  }
  time(&mytime);
  fprintf(fp_log, "--> %s%s %s {%s}<p>\n\n", ctime(&mytime), REMOTE_ADDR, 
          outmsg+4, HTTP_USER_AGENT);
  fclose(fp_log);
   
}


int send_gateway(char *outmsg)
{
   char c;
   char hostname[HNAMELEN];
   FILE *fp;
   register int k ,s;
   struct hostent  *hp;
   struct in_addr  *addr;
   struct sockaddr_in  sin;
   int  port=-1;
   char input_str[220],recv_str[100];
   
   memset(input_str,0x0,sizeof(input_str));
   memset(recv_str,0x0,sizeof(recv_str));

   sprintf(input_str,"%s",outmsg);
   sprintf(hostname,"%s","cmis");
   gethostname(hostname,sizeof(hostname));

   if  (( hp=gethostbyname("cmis")) == NULL) {
	fprintf(stderr,"%s:unknown host.\n","cmis");
	exit(1);
   }

   //port = my_atoport("9800","tcp");
   port = my_atoport("9910","tcp");
   //printf("port [%d]\n",port);
   if ( port == -1 ) {
	fprintf(stderr,"Invalid port number!\n");
	exit(1);
   }

   addr = my_atoaddr("cmis");
   if (addr==NULL)  {
	fprintf(stderr,"Invalid network address!\n");
	exit(1);
   }

   sin.sin_family = AF_INET;
   sin.sin_port = port;
   sin.sin_addr.s_addr = addr->s_addr;
   bzero(sin.sin_zero,8);
   //bcopy(hp->h_addr,&sin.sin_addr,hp->h_length);

   if  (( s=socket(AF_INET,SOCK_STREAM,0)) < 0) {
	perror("client:socket");
	exit(1);
   }
   //printf("connecting to %s on port %d...\n",inet_ntoa(*addr),htons(port));

   if (connect(s,(struct sockaddr *)&sin,sizeof(sin)) < 0) {
	perror("clinet:connect __SET_AT_DEPLOY__;
	exit(1);
   }

   send(s,input_str,strlen(input_str),0);
   memset(recv_str,0x0,sizeof(recv_str));
   read(s,recv_str,100);
   printf("return str [%s]\n",recv_str);

 /*     fp = fdopen(s,"r");

      while ((c=fgetc(fp)) != EOF ) {
  	sprintf(recv_str,"%c",c);
//	putchar(c);
	if (c=='\n')  break;
      } */

   /* for (k=0;k<NSTRS;k++)
	send(s,strs[k],strlen(strs[k]),0); */

   close(s);
   return 0;
   //exit(0);
}


int my_atoport(char *service,char *proto) {
   int port;
   long int lport;
   struct servent *serv;
   char *errpos;

   serv = getservbyname(service,proto);
   //printf("[%s]\n",serv);
   if ( serv!=NULL ) port = serv->s_port;
   else {
/*	lport=strtol(service,&errpos,0);
	if((errpos[0]!=0)||(lport<1)||(lport>65535)) return -1; */
	port=htons(atoi(service));
	//printf("port in function[%d]\n",port);
   }

   return port;
}

struct in_addr *my_atoaddr(char *address) {
   struct hostent *host;
   static struct in_addr saddr;

   /* if(saddr.s_addr!=-1) {
	return &saddr;
   } */

   host=gethostbyname(address);
   if(host!=NULL) {
	return (struct in_addr *)*host->h_addr_list;
   }

   return NULL;
}
