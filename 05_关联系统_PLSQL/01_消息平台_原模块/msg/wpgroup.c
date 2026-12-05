/* Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved. */
#define WEBADMIN        "cmmail@china-motion.com"
#define MAX_MSG_LEN 220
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

void NullForm()
{
   print_title();
   printf("<p>您送出的表格资料不全，请按返回(Back)键重新填写");
   printf("<p>如果有任何疑问，可以联系 <a href='mailto:%s'><i>%s</i></a>", WEBADMIN,WEBADMIN);
   printf("<p>You have sent an empty form.  Please go back and fill out");
   printf("<p>the form properly, or email <a href='mailto:%s'><i>%s</i></a>", WEBADMIN,WEBADMIN);
   printf("<p>if you are having difficulty.");
   printf("<!-- Written by George xu. -->");
printf("<p> </p>");
print_foot();
}

int main()
{
   llist entries;
   char *stnid, *pageno, *pagertype, *firstname, *title, *msg, *backurl, *errbackurl;
   char *passwd , *surname;
   FILE *fp_log;
   char outmsg[1024];
   int  i, result, check_digit_ok;
   time_t mytime;

   char sqlquery[1024];
   int m, n; 
   MYSQL        *myData;
   MYSQL_RES    *res;
   MYSQL_ROW    myrow;

   read_cgi_input(&entries);

   if (strcmp(cgi_val(entries, "stnid"), "null")   == 0 ||
       strcmp(cgi_val(entries, "pageno"), "")      == 0 ||
       strcmp(cgi_val(entries, "pagertype"), "")   == 0 ||
       strcmp(cgi_val(entries, "title"), "")       == 0 || 
       strcmp(cgi_val(entries, "msg"), "")         == 0) {
      NullForm();
      exit(0);
   }

   stnid     = cgi_val(entries, "stnid");
   pageno    = cgi_val(entries, "pageno");
   pagertype = cgi_val(entries, "pagertype");
   passwd    = cgi_val(entries, "passwd");
   surname   = cgi_val(entries, "surname");
   firstname = cgi_val(entries, "firstname");
   title     = cgi_val(entries, "title");
   msg       = cgi_val(entries, "msg");
   backurl   = cgi_val(entries, "backurl");
   errbackurl= cgi_val(entries, "errbackurl");
   print_title();

  
   if (strcmp(pagertype, "C") == 0) {
	if(strcmp(stnid,"gsm") != 0) {
   		  sprintf(outmsg, "web %s %s ", stnid, pageno);
	          strcat(outmsg, "互联网 ");
 		  if ( strcmp(firstname, "")  != 0 ) {
     			 strcat(outmsg, firstname);
	     		 strcat(outmsg, title);
     		  }	 
      		  strcat(outmsg, ":");
	}else {//for gsm send message
                  sprintf(outmsg, "web %s %s ", stnid, pageno);
                  if ( strcmp(firstname, "")  != 0 ) {
                         strcat(outmsg, firstname);
                         strcat(outmsg, title);
                  }
                  strcat(outmsg, ":");

	}
   } 
  if (strcmp(pagertype, "D") == 0) {
     check_digit_ok = 1;
     if(strcmp(stnid,"gsm") !=0 ) {
        for (i = 0; i < strlen(msg); i++) {
          if (!isdigit(msg[i]) &&
              msg[i] != '-' && msg[i] != '[' &&
              msg[i] != ']' && msg[i] != ' ') {
              check_digit_ok = 0;
              break;
           }
        }
     }else {
        for (i = 0; i < strlen(msg); i++) {
          if (!isdigit(msg[i]) && !isalpha(msg[i]) &&
              msg[i] != '-' && msg[i] != '[' &&
              msg[i] != ']' && msg[i] != ' ') {
              check_digit_ok = 0;
              break;
           }
        }

     }	
     
  }

  if (strcmp(pagertype,"D") == 0 ) {
	if(strcmp(stnid,"gsm") != 0 ) {
        	if( check_digit_ok == 0 ) {
      			sprintf(outmsg, "webd %s %s ", stnid, pageno);
      			strcat(outmsg, "互联网 ");
      			strcat(outmsg, firstname);
      			strcat(outmsg, title);
      			strcat(outmsg, ":");
		} else {
			 sprintf(outmsg, "web %s %s ", stnid, pageno);
		}
        }else {
                if( check_digit_ok == 0 ) {
                        sprintf(outmsg, "webd %s %s ", stnid, pageno);
                        strcat(outmsg, firstname);
                        strcat(outmsg, title);
                        strcat(outmsg, ":");
                } else {
                         sprintf(outmsg, "web %s %s ", stnid, pageno);
                }

	}
   }   
  if (strlen(msg) > MAX_MSG_LEN) 
     msg[MAX_MSG_LEN] = '\0';
  
  for (i = 0; i < strlen(msg); i++) 
     if (msg[i] == '\n' || msg[i] == '\t')
        msg[i] = ' ';

  strcat(outmsg, msg);
  if(strcmp(stnid,"gsm") == 0) 
	strcat(outmsg,"(0755-1258)");

  result = send_gateway(outmsg);

  if (result == 0) {
printf("<META HTTP-EQUIV=Refresh CONTENT=3;URL=%s></HEAD>", backurl);
     h1("<center>恭喜！已经成功呼出!");
     printf("<p>Your message sent successful!");
     if (pagertype[0] == 'C') printf("<p>中文机: ");
     else {
	if(strcmp(stnid,"gsm") != 0 )
		printf("<p>数字机: ");
        else
	  	printf("<p>英文机: ");
     }	
     printf("%s<p><p><hr>", msg);
  }
  else {
printf("<META HTTP-EQUIV=Refresh CONTENT=3;URL=%s></HEAD>", errbackurl);
     h1("对不起，呼出失败. Sorry, fail!");
     if(result == 2 && strcmp(stnid,"gsm") == 0 )
	printf("该号码未申请短讯服务!");
     else
     	printf("Return Code:%d\n",result);
  }

  printf("<p>谢谢您使用本系统! 请稍候，系统将自动返回...");
  printf("<p>Thank you! Hold on please, I will auto back...");
  if (result == 0)
  	printf("<p><a href=%s>返回网页传呼(Back)</a></center>", backurl);
  else
	printf("<p><a href=%s>返回</a></center>",errbackurl);

  print_foot();
  list_clear(&entries);

  if ((fp_log = fopen("/tmp/webpaging.log", "a+")) == NULL) {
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
  char bufferout[1024]="";
  char buffer[1024];
  int sock;

  memset(bufferout, 0, 1024);
  memset(buffer, 0, 1024);

  sprintf(bufferout, "%s\n", outmsg);

  sock = make_connection("9903", SOCK_STREAM, "relayserver");
  if (sock == -1) {
     printf("make_connection error!\n");
     return -1;
  }
  sock_puts(sock,bufferout);

  if (sock_gets(sock, buffer, sizeof(buffer)) == -1) {
     connected = 0;
     return -1;
  }

  close(sock);
  return atoi(buffer);

}





