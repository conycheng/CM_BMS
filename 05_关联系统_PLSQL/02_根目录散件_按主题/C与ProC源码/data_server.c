/* Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved. */
#include <fcntl.h>
#include <sys/wait.h>
#include <sys/socket.h>
#include <netinet/in.h>
#include <string.h>
#include <signal.h>
#include <time.h>
#define NULL_STR  "                                                                              "
#define PORTNUMBER 2808
#define STX        0x02
#define MAX_SIZE   32000

static  int sock_id,Log_Fd,en_no=0;
static  char tmp[80], msg[80], in_buf[MAX_SIZE];
static  int Log_Fd=-1;

void daemoninit()
{ if (setsid() == -1)
   { perror("set new group-id fail\n");
     exit(1);
   }
  chdir("/");
  umask(0);
  return;
}

     
void disp_clock(int row, int col)
{  static time_t clock;
   static struct tm *tptr;
   time(&clock);
   tptr = localtime(&clock);
   sprintf(msg,"%02d%02d%02d", tptr->tm_hour, tptr->tm_min, tptr->tm_sec);
// memcpy(in_buf+2,msg,6);
   sprintf(msg,"-->%02d-%02d %02d:%02d:%02d ",
   tptr->tm_mon+1, tptr->tm_mday,tptr->tm_hour, tptr->tm_min, tptr->tm_sec);
   put_scr_mem(row, col, msg);
   return;
}     
void alarm_handle() 
{ alarm(0);
  return;
}

void sig_child()
{ int pid;
  int status;
  while((pid=wait3(&status, WNOHANG, (struct rusage *) 0))>0);
  put_scr_mem(2,10, NULL_STR);
  put_scr_mem(2,10, "Receive child-signal for close ...");
  disp_clock(2,65);
}
        
int read_sock_pack(char *buf, int num, int timeout)
{  int i=0, j=0, k;
   long initial, current;
   j = 0;
   i = 0;
   initial = time(0);
   alarm(timeout);
   do { i = 0;
        if ((i = read(sock_id, buf+j,MAX_SIZE))<=0 )
         { if (i==0)
              j = -1;
           break;
         }
        current = time(0);
        j += i;
   } while (j < num && (current - initial) < timeout);
   alarm(0);
   return j;
}

int write_sock_time(char *buf, int num, int timeout)
{  int i=0, j=0, k;
   long initial, current;
   i=0;
   j=0;
   k = num;
   initial = time(0);
   do { alarm(timeout);
        if ((i = write(sock_id,buf+j,k))<0)
         { perror("Send Data Error\n");
           return -1;
         }
        current = time(0);
        if (i)
           initial = current;
        k -= i;
        j += i; 
      } while (j < num && (current - initial) < timeout);
   alarm(0);
   return j;
}
   
void clnt_init()
{ int i; 
  put_scr_mem(en_no*2+3, 10, NULL_STR); 
  put_scr_mem(en_no*2+3, 10, "Tot-00000 "); 
  disp_clock(en_no*2+3, 65); 
  if (open_msg_que(1))
     { sprintf(tmp,"Open Message Queue 01 Error ! \n");
       put_scr_mem(en_no*2+3, 30, tmp);
       sleep(3);
     }
  return;
}



void process_rec()
{ int  len, rtn_code; 
  char resp_buf[10];
  clnt_init();
  while(1)
   {  put_scr_mem(en_no*2+3, 10, "Reading...    "); 
      memset(in_buf,'\0', sizeof(in_buf));
      rtn_code = 0; 
      if ((len=read_sock_pack(in_buf, 5,99999))<5)
        { put_scr_mem(en_no*2+3, 20, NULL_STR); 
          put_scr_mem(en_no*2+3, 45, "Read Fail.Close "); 
          disp_clock(en_no*2+3, 65); 
          return;
        }
       put_scr_mem(en_no*2+2, 10, NULL_STR); 
       put_scr_mem(en_no*2+2, 10, in_buf); 
       disp_clock(en_no*2+2, 65); 
       put_scr_mem(en_no*2+2, 10, in_buf); 
       if (msg_send(1, (char *) in_buf, len,1L, 1)<0)
          put_scr_mem(en_no*2+3, 10, "Send MsgQ Error           "); 
       if (Log_Fd>=0)
        { write(Log_Fd, msg, strlen(msg));
          write(Log_Fd, "\n",1);
          write(Log_Fd, "RECV:", 5);
          write(Log_Fd, in_buf, len);
          write(Log_Fd, "\n",1);
        }
     strcpy(resp_buf, "00");
     put_scr_mem(en_no*2+3, 40, NULL_STR);
     put_scr_mem(en_no*2+3, 45, resp_buf);
     disp_clock(en_no*2+3, 65); 
     if (write_sock_time(resp_buf,2, 20)< 2)
      { put_scr_mem(en_no*2+3, 45, "Write fail. Close"); 
        disp_clock(en_no*2+3, 65); 
        return;
      }
   }
   return;
}

void init_system(int log_flag)
{ int i;
  open_scr_mem('3');
  init_scr_mem(0,23);
  put_scr_mem(0, 15, "*****  Data Receive Server Monitor ***");
  sprintf(tmp, "Port: %04d   Current task no.: %02d   Log: %01d", PORTNUMBER,en_no,log_flag);
  put_scr_mem(1, 10, tmp);
  put_scr_mem(2, 0, "Msg:");
  for (i=1; i<10; i++) 
  { sprintf(tmp, "(%01d) Recv:",i);
    put_scr_mem(i*2+2,0,tmp);
    put_scr_mem(i*2+3,0,"     Msg:");
  }
 return;
}


int main(int argc, char **argu)
{ struct sockaddr_in name, p_name;
  int child, s, len, n, log_flag=0;
   
  signal(SIGALRM, alarm_handle); 
  signal(SIGINT,SIG_IGN);
  signal(SIGHUP,SIG_IGN);
  signal(SIGQUIT,SIG_IGN);
  signal(SIGPIPE,SIG_IGN);
  signal(SIGTTOU,SIG_IGN);
  signal(SIGTTIN,SIG_IGN);
  signal(SIGCHLD,sig_child); 
  signal(SIGTERM,SIG_IGN); 
  if (argc>1 && argu[1][0]=='1')
     log_flag=1;
  // fork child daemon process
  if (fork())
     exit(0);
  daemoninit(); 
  // create socket
  if ((s=socket(AF_INET,SOCK_STREAM,0))<0)
     { perror("socket error\n");
       exit(1);
     }

  //create the address of the server
  memset(&name,0,sizeof(struct sockaddr_in));
  name.sin_family = AF_INET;
  name.sin_port = htons(PORTNUMBER);
  len = sizeof(struct sockaddr_in);

  // use the wildcard address
  n = INADDR_ANY;
  memcpy(&name.sin_addr,&n, sizeof(long));

  // bind the socket to the address
  if (bind(s, (struct sockaddr *) &name, len) <0) 
   { perror("bind error\n");
     exit(1);
   }
  init_system(log_flag);
  //listen for connection
for (;;)
 { if (listen(s,1)<0) 
   { put_scr_mem(2,10,NULL_STR);
     put_scr_mem(2,10,"listen error close .... ");
     disp_clock(2,65);
     exit(1);
   }

    //accept a connection  
   if ((sock_id = accept(s, (struct sockaddr *)&name,&len))<0)
     continue;  /* Receive one of child task close signal */
   len = getpeername(sock_id, (struct sockaddr *)&p_name, &len);
 
   if (en_no==9) 
      en_no = 1;
   else
      en_no++;
   if ((child=fork())<0)
    { put_scr_mem(2, 10, "Fork Task Error !...  Close ");
      disp_clock(2,65);
      exit(1);
    }
   if (child==0) // child task
    { close(s);
      if (log_flag)
       { sprintf(msg, "/usr/users/1258/process/server%02d.log",en_no); 
         put_scr_mem(en_no*2+3,10,msg);
         sleep(5);
         if ((Log_Fd = open(msg,O_CREAT | O_WRONLY | O_TRUNC, 0666)) < 0)
          { put_scr_mem(en_no*2+3,10,NULL_STR);
            put_scr_mem(en_no*2+3,10,"Open log File Failed!");
            sleep(2);
          }
         else
          { disp_clock(en_no*2+3, 65);
            write(Log_Fd, "#### Open  Connection ####", 26);
            write(Log_Fd, msg, strlen(msg));
          }
       }
      process_rec();
      if (Log_Fd>0) 
       { disp_clock(en_no*2+3, 65);
         write(Log_Fd, "#### Close Connection ####", 26);
         write(Log_Fd, msg, strlen(msg));
         close(Log_Fd);
       }
      close(sock_id);
      exit(0);
    } 
   else       // parent task
    { sprintf(tmp, "Port: %04d   Current task no.: %02d   Log: %01d", PORTNUMBER,en_no,log_flag);
      len = strlen(tmp);
/*    memcpy(tmp+len, ((char *)&p_name.sin_port)+4, 14);
      tmp[len+14] = '\0'; */
      put_scr_mem(1, 10, tmp);
      disp_clock(1, 65);
      sprintf(tmp, "%05d", child);
      put_scr_mem(en_no*2+3, 0, tmp); 
    }
 }
 close(s);
}
	  	    	  
