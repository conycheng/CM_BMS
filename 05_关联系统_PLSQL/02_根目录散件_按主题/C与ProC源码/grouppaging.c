/* Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved. */

#define MYSQL_USER      "ips"
#define MYSQL_PASSWD    "CmIpsSys"
//#define MYSQL_HOST      "202.103.149.42"
#define MYSQL_HOST      "dbserver"
#define MYSQL_GROUP_DB  "ips"

#define MYSQL_BKUSER       "ips"
#define MYSQL_BKPASSWD     "CmIpsSys"
//#define MYSQL_BKHOST      "202.103.149.42"  // "202.96.174.197"
#define MYSQL_BKHOST      "dbserver"  // "202.96.174.197"
#define MYSQL_EMAIL_DB     "ips"

#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <time.h>

#include "mysql.h"
#include "cgi.h"
#include "sock_tools.h"

 typedef struct _retu_code
  {
          char station_id[81];
          char pager[11];
          int retu_code;
  }RETU_INFO;

  RETU_INFO pager_list[200];
  int idx;

int isBlockUser(MYSQL *BKData,char * station_id, char * pager);
int send_gateway(char *outmsg);
void cgiDisplay_Result(int count);
void cgiDisplay_msg(char *msg);

int main()
{
  int retu;
  llist entries;
  FILE *fp_log;

  char *main_id=" ";
  char *second_id=" ";
  char *third_id=" ";
  char *msg=" ";
  char *title=" ";
  char outmsg[512];

  char strSQL[1024];

  int  group_level_main=-1;
  int  group_level_second=-1;
  int  group_level_third=-1; 
  int i; 
  time_t mytime;
  int code=0;

 
  MYSQL *myWPData,*myBKData;
  MYSQL_RES *res;
  MYSQL_ROW myrow;

  memset(pager_list,0x00,sizeof(RETU_INFO)*200);
  read_cgi_input(&entries);
 
 main_id=cgi_val(entries,"group_main_id");
 second_id= cgi_val(entries,"group_second_id");
 third_id= cgi_val(entries,"group_third_id");
 msg= cgi_val(entries,"msg");
 title=cgi_val(entries,"title");


  if(main_id!=NULL)
      group_level_main=1;

  if(second_id!=NULL)
      group_level_second=1;

  if(third_id!=NULL)
      group_level_third=1;
  

myBKData=mysql_real_connect(NULL,MYSQL_BKHOST,MYSQL_BKUSER,MYSQL_BKPASSWD,MYSQL_PORT,NULL,0);

  if(!myBKData)  
  {
	  cgiDisplay_msg("connect to block_user error!");
	  exit(1);
  }
  if(mysql_select_db(myBKData,MYSQL_EMAIL_DB)<0)
  {
	  mysql_close(myBKData);
	  cgiDisplay_msg("Can not select the block_user database!");
	  exit(1);
  }



  myWPData=mysql_real_connect(NULL,MYSQL_HOST,MYSQL_USER,MYSQL_PASSWD,MYSQL_PORT,NULL,0);

  if(!myWPData) 
  {
	  cgiDisplay_msg("connect to database error!");
	  exit(1);
  }
  
  if(mysql_select_db(myWPData,MYSQL_GROUP_DB)<0)
  {
	  mysql_close(myWPData);
	  cgiDisplay_msg("Can not select the database!");
	  exit(1);
  }
  if((group_level_main==1)&&(group_level_second==-1)&&(group_level_third)==-1)
  {
	   sprintf(strSQL,"select stnid,pager,stnname from wp_group_member where group_main_id='%s'" ,main_id);
  }	  
  else if((group_level_main==1)&&(group_level_second==1)&&(group_level_third)==-1) 
  {
	   sprintf(strSQL,"select stnid,pager,stnname from wp_group_member where group_main_id='%s' AND group_second_id='%s'" ,main_id,second_id);
  }
  else if((group_level_main==1)&&(group_level_second==1)&&(group_level_second==1))
  {
       sprintf(strSQL,"select stnid,pager,stnname from wp_group_member where group_main_id='%s' AND group_second_id='%s' AND  group_third_id='%s' ",main_id,second_id,third_id);
	   
  }else
      {
       cgiDisplay_msg("Input Error!");
       exit(1);
      }
  retu=mysql_query(myWPData,strSQL);
  if(retu!=0)
  {
	  mysql_close(myWPData);
	  cgiDisplay_msg(strSQL); 
	  exit(1);
  }

  res=mysql_store_result(myWPData);
  idx=0;
  while ((myrow = mysql_fetch_row(res)))
  { 
	  
     strcpy(pager_list[idx].station_id,myrow[2]);
     strcpy(pager_list[idx].pager,myrow[1]);
     
    

     if(isBlockUser(myBKData,myrow[0],myrow[1])==1)
	 {
		 pager_list[idx].retu_code=99; /*the 99 means:the user is blocked.*/
		 continue;
	 }

        sprintf(outmsg,"pcheck %s %s ",myrow[0],myrow[1]);
        strcat(outmsg,"网上群呼");
        strcat(outmsg,":");
        if(title!=NULL)
           strcat(outmsg,title);
        strcat(outmsg," "); 
        strcat(outmsg,msg);
        
	 code=send_gateway(outmsg);
	 pager_list[idx].retu_code=code;
	 idx++;
  }
  time(&mytime);
  if((fp_log=fopen("/home/ips/log/grouppaging.log","a"))!=NULL)
  {
          
	  fprintf(fp_log,"----->main:%s second:%s third:%s {%s} msg:%s\n",main_id,second_id,third_id,ctime(&mytime),msg);
	  for(i=0;i<idx;i++)
	  {
              fprintf(fp_log,"    %s-%s return code:%d\n",pager_list[i].station_id,pager_list[i].pager,pager_list[i].retu_code);
	  }

    

  fclose(fp_log);
  }

  mysql_close(myWPData);
  mysql_close(myBKData);


  cgiDisplay_Result(idx);
      
   



}

int isBlockUser(MYSQL *BKData,char * station_id, char * pager)
 {
  int retu;
  char strSQL[512];
  MYSQL_RES *res;
  MYSQL_ROW myrow;
  sprintf(strSQL,"select status,passwd,surname from block where stn_id='%s' and page_no='%s' ",station_id,pager);
  retu=mysql_query(BKData,strSQL);
  if(retu==0)
  {
        res=mysql_store_result(BKData);
	myrow=mysql_fetch_row(res);
	if(myrow!=NULL)
           {
               /*new add this line   */
               if(!strcmp(myrow[0],"S"))
                  
             
               /*************************/
		      return 1;
           }

  }
  return 0;
}

int send_gateway(char *outmsg)
{

	char bufferout[1024]="";
	char buffer[10];
        int sock;

	memset(bufferout,0x00,1024);
	memset(buffer,0x00,1024);

	sprintf(bufferout,"%s\n",outmsg);
        sock=make_connection("9903",SOCK_STREAM,"relayserver");
        if(sock==-1)
         {
            cgiDisplay_msg("connect to stratus sock error!");
            exit(1);
         }
	sock_puts(sock,bufferout);
        
	if(sock_gets(sock,buffer,sizeof(buffer))==-1)
         {
            return -1;                   
         }  
        close(sock);
        return atoi(buffer);
}

void cgiDisplay_msg(char *msg)
{ 
  html_header();
  printf("<BODY BACKGROUND=\"/ips/images/1.gif\">");
  printf("<p> %s <p>",msg);
  html_end();
}
void cgiDisplay_Result(int count)
{
 int  PageOK=1;
  int i;

  html_header();
  printf("<BODY BACKGROUND=\"/ips/images/1.gif\">");
  printf("<H1>群呼结果如下</H1>");
  printf("<HR SIZE=10>");
  /*
  for(i=0;i<count;i++)
  {
    if(pager_list[i].retu_code==0)
	{
           printf("%s-",pager_list[i].station_id);
	   printf("%s ",pager_list[i].pager);
	}
  } 
*/ 
  for(i=0;i<count;i++)
  {
    if(pager_list[i].retu_code!=0)
	{
          PageOK=0;
          printf("%s-",pager_list[i].station_id);
          printf("%s ",pager_list[i].pager);
	}
  }
  if (!PageOK)
     printf("\n 以上寻呼失败 ");
  else
     printf("\n 寻呼成功");
  html_end();

  return ;
}


