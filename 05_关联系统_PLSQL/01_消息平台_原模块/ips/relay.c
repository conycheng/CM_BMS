/* Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved. */
/* Internet Paging Relay Server mupp version by Pony Ma, 98.5 */
/* 
   98.6.27 support szptt163
 
   Last Modified By George 98-07-31

   99-04-12  return li_result = -100 is pager stop.
   99-04-20  add pager before check stat and page_type

   MYSQL_HOST  is mysql server!It can use hostname or IP address!
   MYSQL_DB    is database name!
   MYSQL_USER  is epaging database user name!
   MYSQL_PASSWD is epaging database user password!

***********************!!! TO GEORGE !!!********************************
        请严格遵守编写程序的格式! 
具体为：
  1. 统一缩进三格，不用tab, 用空格
  2. 括号内不留空格，关键字如'if'和'for'以及','或';'后要留空格,
     花括号用不对称标示法
     如 for (i = 0; i <= 100; i++) {
           j = 0;
           if (abc[0] == '$') {
              // remark & comment
              ....
           }
        } 
  3. 函数内注释统一用//, 而不用花注释, 除非是函数外的函数头说明或者
     大段的代码用于调试;
  4. 有时需要人为美化格式，如： 
            strcpy(stn_id,  	 myrow[1]);
            strcpy(page_no, 	 myrow[2]);
            strcpy(ls_pagertype, myrow[3]);
            strcpy(ls_passwd, 	 myrow[4]);  
*/

#define MYSQL_USER      "epaging"
#define MYSQL_PASSWD    "cmepaging"
#define MYSQL_HOST      "202.103.134.14"
#define MYSQL_DB        "epaging"

#define MYSQL_USER_IPS      "epaging"
#define MYSQL_PASSWD_IPS    "cmepaging"
#define MYSQL_HOST_IPS      "192.168.119.14"
#define MYSQL_DB_IPS        "ips"

#define ERR_LOG		"/home/ips/log/ep_error.log"
#define FLG_LOG		"/home/ips/log/falungong.log"
#define RELAY_LOG	"/home/ips/log/relay.log"

#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <errno.h>
#include <sys/types.h>
#include <netinet/in.h>
#include <sys/socket.h>
#include <sys/wait.h>
#include <signal.h>
#include <sys/param.h>
#include <netdb.h>
#include <syslog.h>
#include <time.h>
#include <arpa/inet.h>

#include "util.h"
#include "mysql.h"

#include "mupp.h"
#include "ipaging.h"
#include "sock_tools.h"

#define ISP_LEN		20
#define KEY_LEN		20
#define USERID_LEN	40
#define STNID_LEN	20
#define PAGENO_LEN	20
#define BUFFER_LEN    1024
#define DB_FILTER_STRING 40


void terminate();
void daemoninit();
typedef struct T_filterstring{
char filterstring[DB_FILTER_STRING +1];
} T_filterstring;

T_filterstring *get_filter_char(void);
char *db_strcpy(char*,const char*,int);
int  check_filter(char *,T_filterstring *,int );

char check_stat(char *stnid ,char *pageno);
int get_stn(char *stnid,char *pageno );
int get_gsm_stn(char *stnid,char *pageno );

int listensock=-1;
int connectsock=-1;
int bWebPaging = 0;
int iMax=0;

void main(int argc,char *argv[])
{  
 //flag =1 is normal,flag =0 is not close socket 
   int flag;
   int fd; 
   int port;
   int sock;
   int connected=1; 
   char stn_id[STNID_LEN], page_no[PAGENO_LEN], buffer[BUFFER_LEN];
   int li_result; 
   int n,check_digit_ok;
   char sqlquery[BUFFER_LEN];
 
   MYSQL        *myData;
   MYSQL_RES    *res;
   MYSQL_ROW    myrow;

   char isp[ISP_LEN], key[KEY_LEN], userid[USERID_LEN];

   char msgout[BUFFER_LEN], s[BUFFER_LEN], buf[BUFFER_LEN];
   char ls_pagertype[2], ls_passwd[17], ls_status[2];
   int  i, count;
   char ls_limit_time_flag[2], ls_filter_string[256], filter_buf[256];
   // int  ls_begin_time,ls_end_time;
   char ls_begin_time[10],ls_end_time[10];
   char curr_time[10];
   char ls_temp[10];
   char check_temp[30], reppasswd[8], stat[2], pager_type[2];

   char ls_filter_flag[2],filter_string[100];
   time_t mytime;
   struct tm *tp;
   int permit;
   int log_time_permit,log_string_permit;
   T_filterstring *filterstr;
   char log_temp[1000];
   char log_permit[12];

   // verify user input 
   if (argc < 2) {
      printf("Usage : relay port -c|-n\n");
      printf("Default:relay port -c\n");
      exit(1);
   }
  flag = 1;
  if (argc == 3) {
	  if (strcmp(argv[2],"-n") == 0) {
	  			flag = 0;
	  			//socket not close 
	  }
	  else {
	       if (strcmp(argv[2],"-c") == 0 ) {
	       	  flag = 1;
	       	  // is normal ,socket disconnect when one connect has
	       }
	      else {
	         printf("Usage :relay port -c|-n\n");
	         printf("Default:relay port -c\n");
	      }
	  }         			
   }
   
    	  			     	        	   
   	  			     	        	   	  			     	        	   	  			     	        	   
	       
	  			 
   // resolve the argumetn "port" user input 
   port = atoport(argv[1], "tcp");
   if (port == -1) {
      printf("Unable to find service: %s\n",argv[1]);
      exit(1);
   }

   // shield some kinds of signal, in case be bothered 
   signal(SIGINT,  SIG_IGN);
   signal(SIGHUP,  SIG_IGN);
   signal(SIGQUIT, SIG_IGN);
   signal(SIGPIPE, SIG_IGN);
   signal(SIGTTOU, SIG_IGN);
   signal(SIGTTIN, SIG_IGN);
   signal(SIGCHLD, SIG_IGN);
   signal(SIGTERM, terminate);
   filterstr = get_filter_char();
 
   // fork child process 
   if (fork()) exit(0);
  
   // child code 
   // initiate the environments the daemon exists 
   daemoninit();
   openlog("relayszptt", LOG_PID|LOG_CONS, LOG_DAEMON);
   syslog(LOG_INFO, "Internet Paging Daemon starting...");
   


   // wait for connection 
   //   1. for parent process, it will never get out of this function.
   //   2. only child process will go on
   sock = get_connection(SOCK_STREAM, port, &listensock); 
   connectsock = sock;

   // due to the initial valueof connected, step into the while loop 
   // I am not sure weather the server is blocked in this loop or loop 
   // again and again --- ?
   // meybe sleep() is deadly needed!!!??? 

   while (connected) {
      // initializing
      isp[0] = 0;
      key[0] = 0;
      userid[0] = 0;
      sqlquery[0] = 0;
      stn_id[0] = 0;
      page_no[0] = 0;
      buffer[0] = 0;
      memset(buf,0,BUFFER_LEN);
      if (sock_gets(sock, buffer, BUFFER_LEN) < 0) 
         connected = 0;
      else { // if "read" is OK! 
	count = 0;
	write_log(RELAY_LOG,buffer);
         sscanf(buffer, "%s ", isp);
         count += strlen(isp) + 1;
         //modified for szptt -> cmmail 
      
         // sscanf(buffer,"%s",isp);
         // count+=strlen(isp);

         // for szptt163
         if (strcmp(isp, ISP_SZ163) == 0) {
            sscanf(buffer+count, "%s ", key);
            count += strlen(key) + 1;
            if (strcmp(key, KEY_FROM_SZ163) != 0) {
               close(sock);
               exit(0);
            }
         }
 
         if (strcmp(isp, "quit") == 0 || strcmp(isp, "QUIT") == 0 ||
             strcmp(isp, "exit") == 0 || strcmp(isp, "EXIT") == 0) {
            close(sock);
            exit(0);
         }

	 memset(msgout, 0, sizeof(msgout));
         if (strcmp(isp, "stat") == 0 || strcmp(isp, "STAT") == 0) {
            sscanf(buffer+count, "%s %s ", stn_id, page_no);
        if (strcmp(stn_id,"HK") == 0) {
        //      printf("begin  :stn_id:%s,page_no:%s\n",stn_id,page_no);
                        if ( get_stn(stn_id ,page_no) < 0 ) {
                                write_log(RELAY_LOG ,"get station error\n");
                         }
        //               printf("stn_id:%s,page_no:%s\n",stn_id,page_no);
                }
	        if(strcmp(stn_id,"gsm") == 0 || strcmp(stn_id,"GSM") == 0 ) {
                if (get_gsm_stn(stn_id,page_no) < 0)
                        write_log(RELAY_LOG, "get gsm station error");
        }

            mupp_tran('S', stn_id, page_no, msgout);
	    msgout[strlen(msgout)] = '\n';
	        if (sock_puts(sock, msgout) < 0)  connected = 0; 
   		  if (flag == 1 ) connected = 0; 
		break;
			}
         if (strcmp(isp, "rmsg") == 0 || strcmp(isp, "RMSG") == 0) {
            sscanf(buffer+count, "%s %s ", stn_id, page_no);
        if (strcmp(stn_id,"HK") == 0) {
                        if ( get_stn(stn_id ,page_no) < 0 ) {
                                write_log(RELAY_LOG ,"get station error\n");
                         }
                }
	        if(strcmp(stn_id,"gsm") == 0 || strcmp(stn_id,"GSM") == 0 ) {
                if (get_gsm_stn(stn_id,page_no) < 0)
                        write_log(RELAY_LOG, "get gsm station error");
        }

            mupp_tran('M', stn_id, page_no, msgout);
	strcat(msgout, "\n");
	write_log(RELAY_LOG, msgout);
	        if (sock_puts(sock, msgout) < 0)  connected = 0; 
           if (flag == 1 ) connected = 0; 
		break;
			}
 
         if (strcmp(isp, "info") == 0 || strcmp(isp, "INFO") == 0) {
            sscanf(buffer+count, "%s %s ", stn_id, page_no);
       //george add 990514 
	if (strcmp(stn_id,"HK") == 0) {
        	        if ( get_stn(stn_id ,page_no) < 0 ) {
                                write_log(RELAY_LOG ,"get station error\n");
        	         }
        	}
         //george add
          if(strcmp(stn_id,"gsm") == 0 || strcmp(stn_id,"GSM") == 0 ) {
                if (get_gsm_stn(stn_id,page_no) < 0)
                        write_log(RELAY_LOG, "get gsm station error");
        }
 
            mupp_tran('I', stn_id, page_no, msgout);
		strcat(msgout, "\n");
                if (sock_puts(sock, msgout) < 0)  connected = 0;
         if (flag == 1 ) connected = 0; 
	 break;
       }
	
	  if (strcmp(isp, "webd") == 0 || strcmp(isp, "WEBD") == 0 ){
            // handle number pager web paging
            bWebPaging = 1;
            sscanf(buffer+count, "%s %s ", stn_id, page_no);
            count += strlen(stn_id) + strlen(page_no) + 2; // 2 spaces
         }else {
					
         if (strcmp(isp, "web") == 0 || strcmp(isp, "WEB") == 0 ) {  
            // handle web paging
            bWebPaging = 1;
            sscanf(buffer+count, "%s %s ", stn_id, page_no);
            count += strlen(stn_id) + strlen(page_no) + 2; // 2 spaces
         }else {

         if (strcmp(isp, "pcheck") == 0 || strcmp(isp, "PCHECK") == 0 ) {
            // handle web paging
            bWebPaging = 1;
            sscanf(buffer+count, "%s %s ", stn_id, page_no);
            count += strlen(stn_id) + strlen(page_no) + 2; // 2 spaces

          }else {

         if (strcmp(isp, "sec") == 0 || strcmp(isp, "SEC") == 0 || 
         	strcmp(isp,"maild") == 0 || strcmp(isp, "MAILD") == 0 ) {
            // handle web paging
            bWebPaging = 1;
            sscanf(buffer+count, "%s %s ", stn_id, page_no);
            count += strlen(stn_id) + strlen(page_no) + 2; // 2 spaces
	           if(strcmp(stn_id,"gsm") == 0 || strcmp(stn_id,"GSM") == 0 ) {
                if (get_gsm_stn(stn_id,page_no) < 0)
                        write_log(RELAY_LOG, "get gsm station error");
        }

         }

         else {
            sscanf(buffer+count, "%s ", userid);
            count += strlen(userid) + 1;  
            if (strcmp(isp, ISP_SZ163) == 0) {   // pony+ 98.10.2 for szptt163
               sscanf(buffer+count, "%c ", ls_temp);
               count += 2;
            }
         }
	}
       }
      }
         for (i = count ; i < strlen(buffer); i++) {
             sprintf(s, "%c", buffer[i]);
		 strcat(buf, s);
	}
        if(check_filter(buf,filterstr,iMax)==0)
        {
        write_log(FLG_LOG,buf);
        exit(0);
        }
         if (!bWebPaging) {
            myData = mysql_real_connect(NULL, MYSQL_HOST, 
                     MYSQL_USER, MYSQL_PASSWD, MYSQL_PORT, NULL, 0);

 	     if (myData < 0) {
            sprintf(log_temp, "Connect mysql fail: %s\n", buffer);
	        write_log(ERR_LOG, log_temp);
            exit(1);
         }
      
         if (mysql_select_db(myData, MYSQL_DB) < 0) {
            sprintf(log_temp, "Can't select the database\n");
            write_log(ERR_LOG, log_temp);
            mysql_close(myData) ;
            exit(1);
         }
         // strcat(sqlquery, "select * from ");
         strcat(sqlquery,
            "select userid, station,pager,type,passwd,status,limit_time_flag,time_format(begin_time,'H:i'),time_format(end_time,'H:i'),filter_flag,filter_string from "); 
	     strcat(sqlquery, isp);
         strcat(sqlquery, " ");
         strcat(sqlquery, "where userid='");
         strcat(sqlquery, userid);
         strcat(sqlquery, "'");
         n = mysql_query(myData, sqlquery); 
         if (n < 0) { 
            sprintf(log_temp, "table:%s\n", isp);
            write_log(ERR_LOG, log_temp);
            exit(1); 
         }

         res = mysql_store_result(myData) ;
         myrow = mysql_fetch_row(res);

         if (myrow == NULL) {
            sprintf(log_temp, "The user %s can't find in %s table! Please check aliase file and %s table!\n", userid, isp, isp);
            write_log(ERR_LOG, log_temp);
            mysql_free_result(res);
            exit(1);
         }

         strcpy(stn_id,  	 myrow[1]);
         strcpy(page_no, 	 myrow[2]);
         strcpy(ls_pagertype, myrow[3]);
         strcpy(ls_passwd, 	 myrow[4]);  //don't use yet
         strcpy(ls_status, 	 myrow[5]);

	    if (myrow[6] != NULL)
	       strcpy(ls_limit_time_flag, myrow[6]);
	    else
	       strcpy(ls_limit_time_flag, "N");

	    if (myrow[7] != NULL)  
	       strcpy(ls_begin_time, myrow[7]);  
	    else
	       strcpy(ls_begin_time, "00:00");

	    if (myrow[8] != NULL)	
                strcpy(ls_end_time, myrow[8]);
 	    else
	       strcpy(ls_end_time, "00:00");

	    if (myrow[9] != NULL)
               strcpy(ls_filter_flag, myrow[9]);
	    else
	       strcpy(ls_filter_flag, "N");
 	    
	    if (myrow[10] != NULL )
               strcpy(ls_filter_string, myrow[10]);
            else
               strcpy(ls_filter_string, "&&&&&&&&&&&&&&&&&&&&");

            mysql_free_result(res);

            memset(log_temp, 0, 1000);

            strcat(log_temp, "BEGIN RELAY|| ");
            strcat(log_temp, userid);
            strcat(log_temp, ":");
            strcat(log_temp, ls_limit_time_flag);
            strcat(log_temp, " ");
            strcat(log_temp, ls_begin_time);
            strcat(log_temp, " ");
            strcat(log_temp, ls_end_time);
            strcat(log_temp, " ");
            strcat(log_temp, ls_filter_flag);
            strcat(log_temp, " ");
            strcat(log_temp, ls_filter_string);

            write_log("/home/ips/log/ep_track.log", log_temp);

            //if (ls_pagertype[0] == 'C')  // chinese pager
               strcpy(msgout, buf);
          //  else // numeric pager
          //     strcpy(msgout, "2211");  
   
   	    //--------- status & filter control -------------------------
            if (ls_status[0] == 'Y') { // Check Enabled?
               // check time_limit and filters
               permit = 1;

               // if (ls_end_time == 0) ls_end_time = 24;
               if (ls_limit_time_flag[0] == 'Y') {
                  time(&mytime);
                  tp = localtime(&mytime);
                  strftime(curr_time,sizeof(curr_time),"%H:%M",tp);
                  /*
		  printf("curr_time:%s-----\n",curr_time);
		  printf("ls_begin_time:%s\n",ls_begin_time);
	          printf("ls_end_time:%s\n",ls_end_time);
                  */  
                  if (strcmp(ls_begin_time, ls_end_time) > 0) {
                     if (strcmp(curr_time, ls_begin_time) > 0 ||
                         strcmp(curr_time, ls_end_time) < 0)
			permit=0;
                     log_time_permit = permit;
                  } else {
	             if (strcmp(curr_time, ls_begin_time) >= 0 &&
                         strcmp(curr_time,ls_end_time) < 0)
                        permit = 0;
		     log_time_permit = permit;
		  }
                  //printf("time permit:%d-----\n",permit);
               }

               if (permit) {
	          if (ls_filter_flag[0] == 'N') {
                     memset(filter_buf, 0, strlen(filter_buf));
	             for (i = 0; i <= strlen(ls_filter_string); i++) {
        	        if (ls_filter_string[i] != 32   && 
                            ls_filter_string[i] != '\0' && 
                            ls_filter_string[i] != 38 ) {
                           // '&' is 38 
                  	   sprintf(s, "%c", ls_filter_string[i]);
                           strcat(filter_buf, s);
           	        } else {
                           if (strlen(filter_buf) != 0) {
                 	      if (strstr(buf, filter_buf) != NULL) {
                    	         permit = 0;
                                 // printf("buf:%s, filter_buf:%s, 
                                 //    filter_permit:%d\n", buf, 
                                 //    filter_buf, permit);
		 	         break;
                	      } // End if(strstr(buf,filter_buf)  
                           } 
	       	           memset(filter_buf,0,strlen(filter_buf));
        	        } // End if(ls_filter_string[i] ......
    		     } // end for  
	          } else { // ELSE if filter_flag == 'Y' 
	             permit = 0;
	             memset(filter_buf, 0, strlen(ls_filter_string));
                     for (i = 0; i <= strlen(ls_filter_string); i++) {
                        if (ls_filter_string[i] != 32   && 
                            ls_filter_string[i] != '\0' &&
                            ls_filter_string[i] != 38 ) {
                           // '&' is 38 
                           sprintf(s, "%c", ls_filter_string[i]);
 		           strcat(filter_buf, s);
                        } else {
 		           // printf("filter_buf:%s\n",filter_buf);
                           if (strlen(filter_buf) != 0) {   
                              if (strstr(buf,filter_buf) != NULL ) {
         	    	         permit = 1;
         		         log_string_permit = permit;
			         break;
          	       	      }   
                           }   
	                   memset(filter_buf, 0, strlen(ls_filter_string));
                        } 
                     } 
                  }
               } // end if (permit) 
				for (i=n=0;i<150;i++) (unsigned)msgout[i]<=0x80?n=0:n++;
				msgout[i+n%2]=0;
               if (permit)
                    if ( check_stat(stn_id ,page_no ) != 'S' )  {
               		   li_result = mupp_tran('P', stn_id, page_no, msgout);
                    }else { 
			li_result = -100;  
		    }
   		   else
                  	write_log("/home/ips/log/ep_deny.log", buffer);
            } 
   			mysql_close(myData) ;
            // --------------------------------------------------------------  
         } else {  // is webpaging
            strcpy(msgout, buf);
	for (i=n=0;i<300;i++) (unsigned)msgout[i]<=0x80?n=0:n++;
	msgout[i+n%2]=0;

	memset(check_temp ,0 ,30);
        if (strcmp(stn_id,"HK") == 0) {
                if ( get_stn(stn_id ,page_no) < 0 ) {
                                write_log(RELAY_LOG ,"get station error\n");
                 }
        }
	if(strcmp(stn_id,"gsm") == 0 || strcmp(stn_id,"GSM") == 0 ) {
 		if (get_gsm_stn(stn_id,page_no) < 0) 
			write_log(RELAY_LOG, "get gsm station error");
	}
 	if (strcmp(isp, "webd") == 0 || strcmp(isp, "WEBD") == 0) {
                if ( check_stat(stn_id ,page_no) != 'S' ) {
        //               printf("webd\n");
                        li_result = mupp_tran('F',stn_id, page_no ,msgout);
                }
                else {
                    li_result =  -100;
                }
        }else {
  	  if (strcmp(isp, "web") == 0 || strcmp(isp, "WEB") == 0 ) {
              if (check_stat(stn_id ,page_no) != 'S') {
        //             printf("web\n");
                li_result = mupp_tran('P', stn_id, page_no, msgout);
              } else {
                   li_result =  -100;
               }
           }else {
              //The command is pcheck or sec ,pcheck or sec will check stat and pager_type
              //if commnad sec is number pager ,then send 1515 to pager 
	        //check information of pager
	        li_result =  mupp_tran('I',stn_id,page_no,check_temp); 

	//       printf("check_temp:%s\n",check_temp);
	       if (check_temp[0] != ' ') {
	           for(i=0; i<30; i++) 
		      if (check_temp[i] != ' ')
				reppasswd[i] = check_temp[i];
	              else
			  break;
	           reppasswd[i] = '\0';
	       } else {
		        reppasswd[0] = '\0';
		        i = 1;
	        }
        
	        i++; 
	        for(; i<30; i++) {
	               if (check_temp[i] != ' ')
			    pager_type[0] = check_temp[i];
		       else
			    break;
	        }
	        pager_type[1] = '\0';
	/*printf("pager_type[0]:%d,%c\n",pager_type[0],pager_type[0]);
	printf("pager_type:%s\n",pager_type);
	*/
	        i++;
	        for(; i<30; i++) {
		      if (check_temp[i] != ' ')
		           stat[0] = check_temp[i];
	              else
			   break;
	       }
	         stat[1] = '\0';
	/*printf("pager_type:%s\n",pager_type); 
	printf("stat:%s\n",stat);
	*/       
// printf("pcheck\n"); 

	       if (stat[0] != 'S') {
		      if (pager_type[0] =='C') 
	                      li_result = mupp_tran('P', stn_id, page_no, msgout); 
	              else {
      			if (pager_type[0] == 'N') {
      			       check_digit_ok = 1;
      			       for (i = 0; i < strlen(msgout); i++) {
      			               if (!isdigit(msgout[i]) &&
      			                   msgout[i] != '-' && msgout[i] != '[' &&
      			                   msgout[i] != ']' && msgout[i] != ' ') {
      			                  check_digit_ok = 0;
      			                  break;
      			               }
      			             }
        		}
                        if (check_digit_ok == 1 ) 
			   				  	  li_result = mupp_tran('P',stn_id,page_no,msgout);
                         else {
                              if ( strcmp(isp,"sec") == 0 || strcmp(isp,"SEC") == 0) {
                                         //'E' is pageer 1515 for secretary
                                          li_result = mupp_tran('E',stn_id,page_no,msgout);
                                } else {
                                		if(strcmp(isp,"maild") == 0 || strcmp(isp,"MAILD") == 0 ) {
                                			//'M' is pageer 2211 for secretary
                                			li_result = mupp_tran('T',stn_id,page_no,msgout);
                                		 }	
                            	     else
				          						li_result = mupp_tran('F',stn_id, page_no ,msgout);
				          			 	}	
                          }
	              }
		}
		 else        
	              li_result = -100;

        } //end else
       } //end if (strcmp(isp, "webd") == 0 || strcmp(isp, "WEBD") == 0) 
 	          
     }

         if (!bWebPaging) {
            memset(log_temp, 0, 1000); 
            strcat(log_temp, "END RELAY|| ");
            strcat(log_temp, userid);
            strcat(log_temp, ":");
            strcat(log_temp, ls_limit_time_flag);
            strcat(log_temp, " ");
            strcat(log_temp, ls_begin_time);
            strcat(log_temp, " ");
            strcat(log_temp, ls_end_time);
            sprintf(log_permit, "%d", log_time_permit);
            strcat(log_temp, " ");
            strcat(log_temp, log_permit);
            strcat(log_temp, " ");
            strcat(log_temp, ls_filter_flag);
            strcat(log_temp, " ");
            strcat(log_temp, ls_filter_string);
            strcat(log_temp, " ");
            sprintf(log_permit, "%d", log_string_permit);
            strcat(log_temp, log_permit);
            strcat(log_temp, " ");
            strcat(log_temp, " Permit:");
            sprintf(log_permit, "%d", permit);
            strcat(log_temp, log_permit);
      
            write_log("/home/ips/log/ep_track.log", log_temp);
         }
         
         //George add on 1998-07-31
         if (!bWebPaging)
            write_log("/home/ips/log/epaging.log", buffer/*msgout*/);
         else 
            write_log("/home/ips/log/webpaging.log", buffer/*msgout*/);

         // due to the design of sock_gets, '\n' is never stored 
         strcat(buffer,"\n");
         // echo back to the other side 

 	 memset(buffer,0,BUFFER_LEN);
         sprintf(buffer,"%d\n",li_result);
	
         sprintf(log_temp,"Stratus return:%d",li_result);
	 write_log(RELAY_LOG,log_temp);
    //     if (sock_puts(sock, /*buffer*/"OK\n") < 0) {
         if (sock_puts(sock,buffer) ) {
            // but we don't handle the possible error of sock_puts in pop.c ? 
         if (flag == 1 ) 
            connected = 0; 
         else
         	connected = 1;
         }
      }
	if (flag == 1) connected = 0;
   }

   // connection is broken,child process quit 
   close(sock);
   exit(0);
}  

// some initial works that a daemon needs 
void daemoninit()
{
  int fd;

  if (setsid() == -1) 
     exit(1);
  // for(fd=0;fd<NOFILE;fd++) close(fd); 
  chdir("/");
  umask(0);
}

// the method of pop.c is not valid here? for the wait_connection is blocked 
void terminate() 
{
  // should opened socket be handled ? 
  // intr_flag=1; 
}
 
char check_stat(char *stnid ,char *pageno)
{
   char outmsg[1024];

   memset(outmsg ,0 ,1024); 
   if ( mupp_tran('S',stnid,pageno,outmsg) != 0) 
	return 'E';
   else
       return outmsg[0];

}

int get_gsm_stn(char *stnid, char *pageno)
{
      strncpy(stnid,pageno,4);
      strcpy(pageno,pageno+4);
      stnid[4] = '\0';
      pageno[7]='\0';
//printf("stnid:%s\n",stnid);
//printf("pageno:%s\n",pageno);
return 1;
 
}
/*Now for HK Station,990514

  return -1 :error
  return 0:success
  return 1:no exist the station,not define.
*/
int get_stn(char *stnid ,char *pageno )
{
  MYSQL        *myData;
  MYSQL_RES       *res;
  MYSQL_ROW       myrow;

  char sqlquery[1024];
  int i ,n , ret = 0, stnlen_type = 3;
  char *stnlen[3]= {"4","8","10"};
  char alias[16];
  
  struct hostent *hp;
  char **pptr,movestr[20],str[20];
  
  
  if ((hp = gethostbyname("relayserver")) == NULL) {
     perror("get host name error\n");
	printf("gethostbyname error\n");
     return -1;
  }
  pptr=hp->h_addr_list;
  strcpy(movestr,inet_ntop(hp->h_addrtype,*pptr,str,sizeof(str)));
  printf("ip:%s\n",movestr);
  movestr[strlen(movestr)]='\0';

   // Connect mysql server and select database.
 //printf("Connecting mysql server.....\n");
   myData = mysql_real_connect(NULL, movestr, MYSQL_USER_IPS,
                               MYSQL_PASSWD_IPS, MYSQL_PORT, NULL, 0);
 if ( myData == NULL ) {
       printf("ERR: Can't not connect mysql server!\n");
       write_log(RELAY_LOG, "-->   ERR: Can't not connect mysql ");
       mysql_close(myData);
 }

   if (mysql_select_db(myData, MYSQL_DB_IPS) < 0) {
      write_log(RELAY_LOG, "-->  ERR: Can't not select database");
   	mysql_close(myData);
	
   }

for(i=0;i<stnlen_type ;i++) {
  strncpy(alias,pageno, atoi(stnlen[i]) );
  if ( atoi(stnlen[i]) == 4 )
        alias[4] = '\0';
   else
        alias[strlen(alias)] = '\0';
  sprintf(sqlquery,
      "select stnid from station where alias = '%s'",alias);

  n = mysql_query(myData, sqlquery);

   if (n < 0) {
        //write_log(RELAY_LOG,"can't query \n");
        perror("error");
        mysql_close(myData);
        return -1;
   }
   res = mysql_store_result( myData );
   myrow = mysql_fetch_row(res);

   if ( myrow != NULL ) {
        strcpy(stnid,myrow[0]);
        stnid[strlen(stnid)] = '\0';

        strcpy(pageno,pageno + atoi(stnlen[i]) );
        pageno[strlen(pageno)] = '\0';

        ret = 0;
        break;
    }
    else
        ret = 1;
}
        mysql_free_result(res);
        mysql_close(myData);

        return ret;
}
int check_filter(char *msg,T_filterstring *filters,int iMax)
{
 int i;
 for(i=0;i<iMax;i++){
 if(strstr(msg,filters[i].filterstring)!=NULL)
 return 0;
 }
 return 1;
 
 
}
char *db_strcpy(char *dest, const char *orig, int len)
{
        memset(dest, 0, len);
        if (orig != NULL) {
                strncpy(dest, orig, len);
                dest[len] = 0;
        }else   {
                dest[0] = 0;
        }

        return dest;
}
T_filterstring *get_filter_char()
{
  MYSQL           *myData;
  MYSQL_RES       *res;
  MYSQL_ROW       myrow;
  int             i,iMaxRow;
  T_filterstring *filters;
  char sqlquery[1024];

 //printf("Connecting mysql server.....\n");
 myData = mysql_real_connect(NULL, MYSQL_HOST_IPS, MYSQL_USER_IPS,
                               MYSQL_PASSWD_IPS, MYSQL_PORT, NULL, 0);


 if ( myData == NULL ) {
       printf("ERR: Can't not connect mysql server!\n");
       perror("error");
       write_log(RELAY_LOG, "-->   ERR: Can't not connect mysql ");
       mysql_close(myData);
 }

   if (mysql_select_db(myData, MYSQL_DB_IPS) < 0) {
       perror("error");
       write_log(RELAY_LOG, "-->  ERR: Can't not select database");
       mysql_close(myData);
   }

  sprintf(sqlquery,
      "select strings from filterstrings");

   i = mysql_query(myData, sqlquery);

   if (i < 0) {
        write_log(RELAY_LOG,"can't query \n");
        perror("error");
        mysql_close(myData);
        return NULL;
   }
   res = mysql_store_result( myData );
   iMaxRow= mysql_num_rows(res);
   iMax = iMaxRow;
   filters = (T_filterstring *)malloc(sizeof(T_filterstring)*iMaxRow);
   for(i=0;i<iMaxRow;i++){
   myrow = mysql_fetch_row(res);
   db_strcpy(filters[i].filterstring,myrow[0],DB_FILTER_STRING);
   //printf("%s",filters[i].filterstring);
   }

        mysql_free_result(res);
        mysql_close(myData);
        return filters;
}





