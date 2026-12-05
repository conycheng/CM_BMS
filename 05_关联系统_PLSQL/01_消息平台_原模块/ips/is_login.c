/* Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved. */
/* is_login.c
   CGI program for internet secretary login process
   Modified History:


   George :99-05-05 modified login manner. 
*/

#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <time.h>

#include "mysql.h"
#include "cgi.h"
#include "is.h"
#include "sock_tools.h"
#include "sec.h"

/*
#define MYSQL_USER      "ips"
#define MYSQL_PASSWD    "CM$release"
#define MYSQL_HOST      "192.168.101.26"
#define MYSQL_DB        "ips"
*/
#define	SUPERKEY	"8989"
#define	SEC_LOG	"/tmp/secretary.log"
#define 	WEBADMIN	"webmaster@cm.com.cn"

int connected = 1;

int send_gateway(char *outmsg)
{
  char bufferout[1024]="";
  char buffer[1024];
  int sock;

  memset(bufferout, 0, 1024);
  memset(buffer, 0, 1024);

  sprintf(bufferout, "%s\n", outmsg);

  //sock = make_connection("9903", SOCK_STREAM, "relayserver");
  sock = make_connection("9903", SOCK_STREAM, "192.168.101.26");
if (sock == -1) {
     printf("make_connection error!\n");
     return -1;
  }

      sock_puts(sock,bufferout);
  //    printf("bufferout:%s\n",bufferout);
      if (sock_gets(sock,buffer,sizeof(buffer)) == -1) {
        connected = 0;
      }
  //    printf("Server: %s\n",buffer);

  //printf("buffer:%s\n",buffer);

  strncpy(&outmsg[0],&buffer[0],strlen(buffer) );
  outmsg[strlen(buffer)] = '\0';

  close(sock);
  return 0;
}


void NullForm()
{
//   html_begin("表格资料不全");
 printf("Content-type: text/html\n\n");
printf("
<html>

<head>
<title>表格资料不全</title>
<style type='text/css'>
small { font-family: 宋体,simsun; font-size: 9pt }
a{text-transform: none;text-decoration: none;}
a:hover {color:'#Effffff'}
</style>
<meta http-equiv='Content-Type' content='text/html; charset=gb2312'>
<meta name='GENERATOR' content='Microsoft FrontPage 3.0'>
</head>

");
      print_title();
    h1("资料不全");
   printf("<p>您送出的表格资料不全，请按返回(Back)键重新填写");
   printf("<p>如果有任何疑问，可以联系 <i>%s</i>", WEBADMIN);
   printf("<p>You have sent an empty form.  Please go back and fill out");
   printf("<p>the form properly, or email <i>%s</i>", WEBADMIN);
   printf("<p>if you are having difficulty.");
//   html_end();
print_foot();
}

int main()
{
	llist 		entries;
	int		n,i;

	MYSQL		*myData;
	MYSQL_RES	*res;
	MYSQL_ROW	myrow;
	
	char	sqlquery[1024];
	char	*stnid,*pageno,*replypw,code[11];
	char	pager_type;
	char	outmsg[1024], yearbuf[10];
  	struct tm     *currtime;
  	time_t        mytime; 

// Read cgi values
   read_cgi_input(&entries);
   if ( !strcmp(cgi_val(entries,"stnid"),"") ||
	!strcmp(cgi_val(entries,"pageno"),"") )  {
//	show_html_page("/nullform.htm");
     NullForm();
	exit(0);
	}

   stnid   = newstr(cgi_val(entries, "stnid"));
   pageno  = newstr(cgi_val(entries, "pageno"));
   replypw = newstr(cgi_val(entries, "replypw"));


   html_header();
   printf("<HEAD><TITLE>润迅网络秘书</TITLE>
	<META HTTP-EQUIV=Refresh CONTENT=5;URL='%s'></HEAD>",BACK);   
   print_title();
   sprintf(outmsg,"stat %s %s",stnid,pageno);
//printf("outmsg:%s\n",outmsg);

  i = send_gateway(outmsg);

 // printf("i=%d\n",i);
  if (i < 0) {
        printf("不能连接系统网关,请和系统管理员联系!");
   //     html_end();
	print_foot();
        exit(0); 
  }
  //printf("outmsg:%s\n",outmsg);

   if (outmsg[0] == 'S') {
      h1("客户已经停机!");
	print_foot();
     // html_end();
      exit(0);
   }

   if (strcmp(replypw, SUPERKEY) == 0) {
      h1("超级用户状态");
      //printf("此用户密码为: %s<p>", &outmsg[1]);
   } else if (strcmp(replypw, &outmsg[1]) != 0) {
      h1("覆台密码不符!");
      // Loging
     write_log(SEC_LOG,"password not correctly!");
     print_foot();
     //html_end();
            exit(0);
   }


// Connect mysql server
   myData = mysql_real_connect(NULL, MYSQL_HOST, MYSQL_USER,
                                   MYSQL_PASSWD,MYSQL_PORT,NULL,0);

  if (myData == NULL) {
      printf("Connect :Can't connect Oracle Database! ");
      CGI_err("没法连接Oracle数据库服务器");
       print_foot();
     // html_end();
      exit(1);
   }

   if (mysql_select_db(myData, MYSQL_DB) < 0) {
      printf( "Can't select the  database !\n" ) ;
      mysql_close( myData ) ;
        print_foot();
	//html_end();
      exit(0);
   }

  sprintf(sqlquery,"select * from session where stnid='%s' and pageno='%s'",stnid ,pageno);
  if ( mysql_query(myData,sqlquery) < 0 ) {
        CGI_err("无法读取操作数据！");
          print_foot();
	//html_end();
        exit(0);
  }
   res = mysql_store_result(myData);
   myrow = mysql_fetch_row(res);

// Make an access code,
//  9 digit random char ( letter and number).
  sprintf(code,"%s",randstr(9));

// If the user logined before, just update the code and and IP
// or insert a new one.

  if ( myrow == NULL )  {
        sprintf(sqlquery,"insert into session (stnid,pageno,code,remote_addr,http_x_forwarded_for) values('%s','%s','%s','%s','%s')",
                stnid,pageno,code,REMOTE_ADDR,HTTP_X_FORWARDED_FOR);
        n=mysql_query( myData,sqlquery);
        }
  else  {
        sprintf(sqlquery,"update session set code='%s',remote_addr='%s' ,http_x_forwarded_for = '%s' where stnid='%s' and 
		pageno = '%s' ",
                code,REMOTE_ADDR,HTTP_X_FORWARDED_FOR,stnid,pageno);
        n=mysql_query( myData,sqlquery);
  }
  if ( n <0 )  {
        CGI_err("无法更新操作数据！");
          print_foot();
	//html_end();
        exit(0);
  }

   mysql_free_result(res);

  time(&mytime);
  currtime = localtime(&mytime);

strftime(yearbuf, sizeof(yearbuf), "%Y", currtime);
// Every thing is ok, so goto the query CGI.
printf("
<script language='JavaScript'><!--
location='http://%s%sis_query?stnid=%s&pageno=%s&code=%s&year=%s&month=%i&day=%i'
// --></script>",HTTP_SERVER,CGI_PATH,stnid,pageno,code,yearbuf,now().tm_mon+1,now().tm_mday);

	  print_foot();
	//html_end();
	exit(0);
}
