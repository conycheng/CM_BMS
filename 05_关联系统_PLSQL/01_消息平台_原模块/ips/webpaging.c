/* Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved. */
/*
  Modified History!
  George :99-05-05, add send_gateway() return code;
  George :99-04-08,add check passwd and surname
  Change table name  block_user to block.and add two column(passwd ,surname). 
  George :99-03-18 ,Add number pager page chinese and english to file message.
 
  webpaging.c  cgi program  
  98.5.3
  98.6.10 add msql access for block_user
  98.8.20 add dynamic backurl which transfer from form hidden field
*/


#define WEBADMIN        "webmaster@cm.com.cn"
#define MAX_MSG_LEN 220

#define MYSQL_USER      "ips"
#define MYSQL_PASSWD    "CmIpsSys"
#define MYSQL_HOST      "202.103.149.42"
//#define MYSQL_HOST	"dbserver"
#define MYSQL_DB        "ips"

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
int hk_send_gateway(char *outmsg);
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

int main()
{
   llist entries;
   char *stnid, *pageno, *pagertype, *firstname, *title, *msg, *backurl;
   char *passwd , *surname;
   FILE *fp_log;
   char outmsg[1024];
   int  i, result, check_digit_ok;
   //char back_url[100] = "webpage.htm";
   time_t mytime;

   // 98.6.10 for block_user
   char sqlquery[1024];
   int m, n; 
   /* mysql */
   MYSQL        *myData;
   MYSQL_RES    *res;
   MYSQL_ROW    myrow;

   read_cgi_input(&entries);

   if (strcmp(cgi_val(entries, "stnid"), "null")   == 0 ||
       strcmp(cgi_val(entries, "pageno"), "")      == 0 ||
       strcmp(cgi_val(entries, "pagertype"), "")   == 0 ||
  //     (strcmp(cgi_val(entries, "firstname"), "")  == 0 &&
   //     strcmp(cgi_val(entries, "pagertype"), "C") == 0) ||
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
/* 
   html_header();
   printf("<HEAD><TITLE>润迅 Web Paging</TITLE>\n");
   if (strlen(backurl) > 0)  
      printf("<META HTTP-EQUIV=Refresh CONTENT=3;URL=%s></HEAD>", backurl);
   printf("<BODY bgcolor=#F0F8FF>");
*/
print_title();
   printf("<META HTTP-EQUIV=Refresh CONTENT=3;URL=%s></HEAD>", backurl);
/*
printf("stnid:%s\n",stnid);  		//呼台
printf("pageno:%s\n",pageno);  		//呼机号码
printf("pagertype:%s\n",pagertype); 	//户机类型
printf("surname:%s\n",surname);  	//对方的姓
printf("firstname:%s\n",firstname);  	//自己的姓
printf("passwd:%s\n",title);   		//密码
printf("msg:%s\n",msg);   		//信息
printf("backurl:%s\n",backurl);
*/
//add check user status in status ,99-04-08
/*   memset(outmsg, 0, 1024);
   if (mupp_tran('S', stnid, pageno, outmsg) != 0) {
      printf("连接传呼系统出错！请联系: %s", WEBADMIN);
     // html_end();
     print_foot();
      exit(0);
   }
   if (outmsg[0] == 'S') {
      h1("客户已经停机!");
      //html_end();
      print_foot();
      exit(0);
   }
*/
   // check if block?  98.6.10 -------------------------------
   // now insert this entry into sql database
   myData = mysql_real_connect(NULL, MYSQL_HOST, MYSQL_USER, 
                               MYSQL_PASSWD, MYSQL_PORT, NULL, 0);

   if (myData < 0) {
      printf("Can't connect Oracle Database!");
      //html_end();
      print_foot();
      exit(1);
   }

   if (mysql_select_db(myData, MYSQL_DB) < 0) {
      printf( "Can't select the  Oracle database !\n" ) ;
      mysql_close( myData ) ;
//      html_end();
      print_foot();
      exit(0);
   }

   sprintf(sqlquery, 
      "select status ,passwd ,surname  from block where stn_id='%s' and page_no = '%s'", 
      stnid, pageno);

   n = mysql_query(myData, sqlquery);
   if (n < 0) {
      printf("Error in select query!");
      //html_end();
      print_foot();
      exit(0);
   }

   res = mysql_store_result(myData);
   myrow = mysql_fetch_row(res);
   
 if (myrow != NULL) {
	if ( strcmp(myrow[0] ,"S") == 0 )  {
	      printf("对不起，%s-%s  客户已经申请取消网页传呼!", stnid, pageno);
	      printf("<p>Sorry, %s-%s has stop the webpaging services!",stnid,pageno);	
	      //html_end();
	      print_foot();
      	      mysql_free_result(res);
      	      exit(0);
        }
        else {   
	      	if ( myrow[1] != NULL && strcmp(myrow[1],"") != 0 ) {
		      if ( myrow[2] != NULL && strcmp(myrow[2],"") != 0 ) {	
			//printf("myrow[1]:%sok",myrow[1]);
			if ( strcmp(passwd ,myrow[1]) !=0 || strcmp(surname ,myrow[2] ) != 0) { 	
                             printf("对不起，传呼该 %s-%s  客户需验正密码和机主姓,请输入正确的密码和机主姓!", stnid, pageno);
				printf("<p>Sorry, The user need check password and surname,please input correct password and surname!",
					stnid,pageno);	   	
     			     //html_end();
     			     	     print_foot();
     			     mysql_free_result(res);
     			     exit(0);
			 }
	              }
                      else {
		    	   if (strcmp(passwd ,myrow[1]) != 0 )  {
				printf("对不起，传呼该 %s-%s  客户需验证密码，请输入正确的密码!", stnid, pageno);							printf("<p>Sorry, The user need check password,please input correct password!",stnid,pageno);
     				//html_end();
     				print_foot();
     				mysql_free_result(res);
     				exit(0);
			   }
                      }
                 }
                 else {
			if ( strcmp(surname , myrow[2] ) != 0 ) {
			     printf("对不起，传呼该  %s-%s  客户需验证机主姓，请输入正确的机主姓!", stnid, pageno); 		
     			     printf("<p>Sorry,The user need check surname ,please input correct surname!",stnid,pageno);

				//html_end();
     			     print_foot();
     			     mysql_free_result(res);
     			     exit(0);
                         }
                 }
    }
  }
   mysql_free_result(res);
   //---------------- end of access msql -----------------

  // sprintf(outmsg, "web %s %s ", stnid, pageno);
  
   if (strcmp(pagertype, "C") == 0) {    //中文机
	if(strcmp(stnid,"gsm") != 0) {
   		  sprintf(outmsg, "web %s %s ", stnid, pageno);
	          strcat(outmsg, "@互联网 ");
 		  if ( strcmp(firstname, "")  != 0 ) {
     			 strcat(outmsg, firstname);
	     		 strcat(outmsg, title);
     		  }	 
      		  strcat(outmsg, ":");
	}else {//for gsm send message
                  sprintf(outmsg, "web %s %s ", stnid, pageno);
//                  strcat(outmsg, "互联网 ");
                  if ( strcmp(firstname, "")  != 0 ) {
                         strcat(outmsg, firstname);
                         strcat(outmsg, title);
                  }
                  strcat(outmsg, ":");

	}
   } 
  if (strcmp(pagertype, "D") == 0) {   //数字机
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
      			//strcat(outmsg, "@互联网 ");
      			strcat(outmsg, firstname);
      			strcat(outmsg, title);
      			strcat(outmsg, ":");
		} else {
			 sprintf(outmsg, "web %s %s ", stnid, pageno);
		}
        }else {
                if( check_digit_ok == 0 ) {
                        sprintf(outmsg, "webd %s %s ", stnid, pageno);
                       // strcat(outmsg, "互联网 ");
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

  //if (strcmp(pagertype, "C") == 0) 
  //   strcat(outmsg, " [www.cmmail.com]"); 
/*  if (strcmp(pagertype, "D") == 0) {
     check_digit_ok = 1;
     for (i = 0; i < strlen(msg); i++) {
       if (!isdigit(msg[i]) && 
           msg[i] != '-' && msg[i] != '[' &&
           msg[i] != ']' && msg[i] != ' ') {
          check_digit_ok = 0;
          break; 
       }
     }
*/
    /*Comment by George on 99-03-17.Digit pager can send chinese & english */ 
     /*
	if (!check_digit_ok) {
        printf("<TITLE>Webpageing Reject</TITLE>\n");
        h1("信息不合法 Web Paging Message Invalid!");
        printf("<p>数字机只能输入数字信息, 空格, -, [ 和 ]");
        printf("<p>Numeric Pager accept digits, space, -, [ and ] only.");
        printf("<a href=%s>请返回(Back)</A>\n", backurl);
        //html_end();
        print_foot();
        list_clear(&entries);
        return 0;
     }
  }
*/
  /*
  if (atoi(pageno) <= 7) {
     h1("禁止传呼此用户 Account Blocked!\n");
     printf("<p>此用户由于特殊原因禁止传呼!");
     printf("<p>Sorry, this VIP account is blocked for web paging.");
     html_end();
     exit(0);
  }
  */
 
   
 // write_log("/tmp/web.log",outmsg);  
//printf("outmsg:%s\n",outmsg);
  if (strcmp(stnid,"HK")!=0)
  result = send_gateway(outmsg);
else result = hk_send_gateway(outmsg);
  if (result == 0) {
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
     h1("对不起，呼出失败. Sorry, fail!");
     if(result == 2 && strcmp(stnid,"gsm") == 0 )
	printf("该号码未申请短讯服务!");
     else
     	printf("Return Code:%d\n",result);
  }

  printf("<p>谢谢您使用本系统! 请稍候，系统将自动返回...");
  printf("<p>Thank you! Hold on please, I will auto back...");
  printf("<p><a href=%s>返回网页传呼(Back)</a></center>", backurl);

  //html_end();
  print_foot();
  list_clear(&entries);

  // Loging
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

//  return 0;
}
int hk_send_gateway(char *outmsg)
{
  char bufferout[1024]="";
  char buffer[1024];
  int sock;

  memset(bufferout, 0, 1024);
  memset(buffer, 0, 1024);

  sprintf(bufferout, "%s\n", outmsg);

  sock = make_connection("9903", SOCK_STREAM, "192.168.119.15");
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

//  return 0;
}





