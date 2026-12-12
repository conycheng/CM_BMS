/* Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved. */
/*
   *  post.pc
 *
   *  This program connects to ORACLE, declares and opens a cursor, 
 *  fetches the data that is BMS-application sending to paging system.
 *  Then send the data to the Stratus Paging system according async_hook
 *  protocol, and puts the responsed data into the postdata table
 *  and wait for BMS-application reading.
 *  
 *  
 */     
#include <stdio.h> 
#include <sqlca.h>
#include <stdio.h>
#include <ctype.h>
#include <fcntl.h>
#include <termio.h>
#include <termios.h>
#include <time.h>
#include <curses.h>
#include <signal.h>
#include <errno.h>
#include "post.h"

static char in_buf[700], out_buf[700], tmp_buf[700], str_buf[700], sysid;
static struct termio Tsaved;
static int msg_no, seq_no, try_num, in_len=0, stage=1;
static int Port_Fd,  Act_Fd, Err_Fd, Tot_Act, Cur_Act, 
	   pre_time,  cur_time, Log_Fd, Tot_Count, Err_Count;
static ACTION act_slot[10];
static Hook_Pag SAM_PAG;
static POST_REC post_rec;
static Hook_Acc str_acc;   


main() 
{ int null_loop = 1; 
  struct post_rec *post_ptr; 
  char username[40]; 
  char password[40]; 

/* Connect to ORACLE. */ 
  signal(SIGALRM, alarm_handle);
  signal(SIGINT,  quit_handle);
  strcpy(username, "BMS"); 
  strcpy(password, "__SET_AT_DEPLOY__"); 
  EXEC SQL WHENEVER SQLERROR DO sql_error("ORACLE error--");
  EXEC SQL CONNECT :username IDENTIFIED BY :password; 
  printf("\nConnected to ORACLE as user: %s\n", username); 
  if (!init_para())
     { printf("Init parameter error\n"); 
       exit(0);
     }
 
/* Declare the cursor. All static SQL explicit cursors
 * contain SELECT commands. 
 */
  EXEC SQL DECLARE postcur CURSOR FOR         
       SELECT * 
           FROM POSTDATA
           WHERE RESPCODE='  ' 
           FOR UPDATE OF RESPCODE, CONTENT; 

/* Open the cursor.   
   EXEC SQL OPEN postcur;   */
 
   EXEC SQL WHENEVER NOT FOUND DO break; 
   for (;;)
    {
        EXEC SQL OPEN postcur; 
        null_loop = 1;
        memset(tmp_buf, '\0', 700);
        for (;;) 
        { 
          EXEC SQL FETCH postcur INTO :post_rec; 
          if (post_rec.sysid[0] != sysid)
             continue;
          null_loop = 0;  
          /*memset(post_rec.content, post_rec.pagerid[0], 455);
           Tot_Count = Tot_Count + 1;
          strcpy(post_rec.respcode, "88");
          memcpy(tmp_buf, post_rec.content, 152);
          put_str(3, 6, tmp_buf);*/
          process_cs();     
          EXEC SQL UPDATE POSTDATA
                   SET RESPCODE=:post_rec.respcode,
                       CONTENT=:post_rec.content
                   WHERE CURRENT OF postcur;    
        } 
        EXEC SQL CLOSE postcur;
        EXEC SQL COMMIT;    
        if (null_loop==1)
          { proc_act();      
            if (test_call()) 
               sleep(SLEEP_TIME);
          }
	 null_loop = 1; 
        if (pre_time > cur_time)   /****   Next Day ******/
           { put_str(23, 1, "Next Day");
             init_act();  
           }
    }
    EXEC SQL COMMIT WORK RELEASE; 
    exit(0); 
} 


/****    Process BMS Transaction Record  *****/
int process_cs()
 { static  char tmp1[10], tmp2[10], tmp3[10], tmp4[10], tmp5[10];
   static  char cont[97], new_id[9], pager_id[11];
   static int status, fd, i;
   static Hook_Acc *tmp_str;

   memset(str_buf, '\0', 700);
   memset(out_buf, '\0', 700);
   memset(in_buf, '\0', 700);
   status =0;
   if (post_rec.actcode[0]=='W' || post_rec.actcode[0]=='M' || post_rec.actcode[0]=='D' ) 
     {  memcpy(str_buf, post_rec.content, sizeof(Hook_Acc)); 
        write(Log_Fd, post_rec.posttime,strlen(post_rec.posttime));
        write(Log_Fd, post_rec.actcode, strlen(post_rec.actcode));
        write(Log_Fd, post_rec.operator, strlen(post_rec.operator));
        write(Log_Fd, post_rec.pagerid, strlen(post_rec.pagerid));
        write(Log_Fd, post_rec.content, strlen(post_rec.content));
        write(Log_Fd, "\n", 1);
     }
   switch(post_rec.actcode[0])
    { case 'R':      /* Read CDB  */
	       status = hook_tran(post_rec.pagerid, 'R');
	       if (status)
		  memcpy(post_rec.content, in_buf+16, sizeof(Hook_Acc));
/*        write(Log_Fd, in_buf+16, sizeof(Hook_Acc));
        write(Log_Fd, "\n", 1);  */
	       break;
      case 'M':  /*   modify CDB  */
	       status = hook_tran(post_rec.pagerid, 'R');
	       if (status)
                { modi_str_acc(in_buf+16, str_buf);
	          status = hook_tran(post_rec.pagerid, 'C');
                }
               break; 
      case 'W':      /*write CDB    */
	       /* hook_tran(post_rec.pagerid, 'D'); */ /* pony mask ! */
               memset(out_buf, '\0', 700);
               memset(in_buf, '\0', 700);
	       if (status = hook_tran(post_rec.pagerid, 'A'))
                { memset(out_buf, '\0', 700);
                  memset(in_buf, '\0', 700);
                  memcpy(SAM_PAG.c_msg, GREET_N, strlen(GREET_N));
                  memcpy(SAM_PAG.f_msg, SAM_PAG.c_msg, 10);
                  memcpy(str_buf, &SAM_PAG, sizeof(Hook_Pag));
/*	          hook_tran(post_rec.pagerid, 'P');  */
                }
	       break;   
      case 'T':      /*write CDB    */
	       hook_tran(post_rec.pagerid, 'D');
               memset(out_buf, '\0', 700);
               memset(in_buf, '\0', 700);
               memcpy(str_buf, SAM_ACC, sizeof(Hook_Acc));
	       if (status = hook_tran(post_rec.pagerid, 'A'))
                { memset(out_buf, '\0', 700);
                  memset(in_buf, '\0', 700);
                  memcpy(SAM_PAG.c_msg, GREET_N, strlen(GREET_N));
                  memcpy(SAM_PAG.f_msg, SAM_PAG.c_msg, 10);
                  memcpy(str_buf, &SAM_PAG, sizeof(Hook_Pag));
  	          hook_tran(post_rec.pagerid, 'P');    
                }
	       break;  
     case 'P':      /* Paging Customer */
               memcpy(str_buf, post_rec.content, sizeof(Hook_Pag));
/*               memcpy(SAM_PAG.c_msg, GREET_C, strlen(GREET_C));
               memcpy(str_buf, &SAM_PAG, sizeof(Hook_Pag));  */
	       status = hook_tran(post_rec.pagerid, 'P');
	       break;
     case 'D':      /* Dele Customer CDB   */
	       status = hook_tran(post_rec.pagerid, 'D');
	       break;
     case 'S':     /* Scan Station Customer */
	    if ((fd = open("/usr/bms/station.txt", O_CREAT | O_WRONLY, 0777))<0)
	     { sprintf(tmp_buf, "Open Station File Failed ! %s\n", cont);
               put_str(23, 10, tmp_buf);
	       return(0);
	     }
	    lseek(fd, 0L, SEEK_END);
	    memset(cont, ' ', 80);
            if (pager_id[0]=='A')
             { memset(cont, '0', 3);
               memcpy(&cont[3], &pager_id[1],2);
             }
            else
             { cont[0] = '0';
               memcpy(&cont[1], &pager_id[0], 4);
             }
	    for(i=1; i<=9999; i++)
	      { sprintf(&pager_id[6], "%04d", i);
                memset(out_buf, '\0', 700);
                memset(in_buf, '\0', 700);
	        if (status = hook_tran(pager_id, 'R'))
		 { tmp_str = (Hook_Acc *)(in_buf+16);
                   if (tmp_str->status=='A')
                    { memcpy(&cont[5], &pager_id[6],4);
                      memcpy(&cont[10], &tmp_str->status, 1);
                      memcpy(&cont[12], tmp_str->capcode1, 7);
                      memcpy(&cont[20], "NG 000", 6);
                      memcpy(&cont[27], tmp_str->capcode2, 7);
                      memset(&cont[34], '\n', 1);
                      memset(&cont[35], '\0', 1);
		      write(fd, cont, strlen(cont));
                    }
		 }
               }
	    close(fd);
            break;
    }
   Tot_Count++;
   if (!status) 
    { strcpy(post_rec.respcode, "01");
      Err_Count++;
      write(Err_Fd, in_buf, strlen(in_buf));
      write(Err_Fd, "\n", 1);
    }
   else 
     strcpy(post_rec.respcode, "00");
 }

void modi_str_acc(char *in_msg, char *out_msg)
 { Hook_Acc *tmp1;
   int i;
   tmp1 = (Hook_Acc *) out_msg;
   for (i=0; i<sizeof(Hook_Acc); i++)
     {  if (out_msg[i] == '@')
           out_msg[i] = in_msg[i];
     }
   memcpy(tmp1->ips_pn,"1 ", sizeof(tmp1->ips_pn));
 } 

      
int hook_tran( char *pager_id,  char tran_type)
 { int ret_code, send_msg_len;

  out_buf[0] = STX;
  do {
    stage = 1;
    switch(tran_type)
    { case 'P':
           sprintf(&out_buf[1],"%02d%02dP%s%s",seq_no,msg_no,
                   pager_id,str_buf);
           break; 
      case 'A':
           sprintf(&out_buf[1],"%02d%02dA%s%s",seq_no,msg_no,pager_id,str_buf);
           break;
      case 'R':
           sprintf(&out_buf[1], "%02d%02dR%s", seq_no, msg_no, pager_id);
           break;
      case 'C':
           sprintf(&out_buf[1],"%02d%02dC%s%s",seq_no,msg_no,pager_id,str_buf);
           break;
      case 'D':
           sprintf(&out_buf[1], "%02d%02dD%s", seq_no, msg_no, pager_id);
           break;
      others: return 0;
    }
     send_msg_len = strlen(out_buf)+2;
     out_buf[send_msg_len-2]=check_sum(out_buf);
     out_buf[send_msg_len-1]=ETX;
   } while ((ret_code = send_pack(send_msg_len)) == 2);
   return ret_code;
 }

int send_pack(int out_len)
  { int finish=0, sta1_flag=0, sta2_flag=0, ret_code=1;

    finish=sta1_flag=sta2_flag=0;
    ret_code=1;
    try_num = 0; 
    while (!finish)
     { if (try_num == MAX_TRY)
        { stage = 1;
          sync_hook();
	  msg_no = 0;
	  seq_no = 0;
          return 2;
	}  
    	sta1_flag = 0;  
	while (try_num < MAX_TRY && !sta1_flag)
	 { if ( !com_write_port_time(out_buf, out_len, TIME_OUT) ||
                !com_read_pack_time(in_buf, TIME_OUT) || !verify(in_buf,1))
             try_num++;
	   else
	    { try_num = 0;
	      sta1_flag = 1;
              stage = 2;
	    } 
	 }    
        while (try_num < MAX_TRY && !sta2_flag)
        { if (!com_read_pack_time(in_buf, TIME_OUT) || !(ret_code=verify(in_buf,2)))
             try_num++;
	  else
	   { ack_hook(' ');
	     sta2_flag = finish = 1;
	     msg_no++;
	     if (msg_no > 99)
	        msg_no = 0;
	     seq_no++;
     	     if (seq_no > 99)
	        seq_no = 0;
	   }
	}
     }  
   if (ret_code!=1)
      ret_code = 0;
   return ret_code;
 }
             
int verify(char *chk_str, int type)
  { int imsg_no, iseq_no;
    char i_ack, i_acode, i_sum;
    return 1;
    memcpy(tmp_buf, in_buf, 700);
    i_sum = in_buf[in_len-2];
    tmp_buf[in_len-2] = 0x0;
    if (i_sum != check_sum(tmp_buf))
     { put_str(23,10, "Check_sum Error !");
     }   
    if (type == 1)  
     { sscanf(chk_str+1, "%c%02d%c%c", &i_ack,&iseq_no,&i_acode, &i_sum);
       if (i_ack != ACK || iseq_no != seq_no || i_acode == 'E')
          return 0;
     }
    else
     { sscanf(chk_str+1, "%02d%02d%c", &iseq_no, &imsg_no, &i_acode);
       if (imsg_no != msg_no || iseq_no != seq_no)
          return 0;
       else 
         if (i_acode=='E')
            return -1;
     }	  
    return 1; 
}
    	        
int init_para()
  { static FILE *ftr;
    static  char dev_file[50], err_file[50], log_file[50];
    static int num=0;
    if ((ftr = fopen(INIT_FILE, "r")) == NULL)
       return(0);
    fscanf(ftr,"%c %s %s %s %d", &sysid, dev_file, err_file,log_file);
   if ((Err_Fd = open(err_file, O_RDWR | O_CREAT, 0666)) < 0)
    { printf("Open Error Log File Failed: %s !\n", err_file);
      return(0);
    }
   if ((Log_Fd = open(log_file, O_RDWR | O_CREAT, 0666)) < 0)
    { printf("Open Transaction Log File Failed: %s !\n", log_file);
      return(0);
    }
   
   lseek(Err_Fd, 0L, SEEK_END);
   lseek(Log_Fd, 0L, SEEK_END);

   Tot_Act = 0;
   
   if (!com_open_port(dev_file))
      { printf("Open Port Error !");
	exit(1);
      }
    init_act();
    put_str(23, 10, "Sync .....!");
    sync_hook();
    SAM_PAG.repeat = 'N';
    SAM_PAG.l_repeat = 'N';
/*    SAM_PAG.tone_type = 'D';  */
    strcpy(SAM_PAG.f_msg, "888");
    strcpy(SAM_PAG.c_msg, "888");
    memset(&SAM_PAG.f_msg[3], ' ',sizeof(SAM_PAG.f_msg)-3);
    memset(&SAM_PAG.c_msg[3], ' ',sizeof(SAM_PAG.c_msg)-3);
    return(1);
}

void init_act()  
{  FILE *ftr;
   time_t clock;
   struct tm *tptr;

   initscr();                                   
   refresh();
   Tot_Act = Cur_Act = Tot_Count = Err_Count = 0;
   time(&clock);
   tptr = localtime(&clock);
   cur_time = 60*tptr->tm_hour + tptr->tm_min;
   pre_time = cur_time;
   put_str(0, 20, "POST DATA TO STRATUS MONITOR");
   sprintf(tmp_buf, "----------------------------          %c   %02d-%02d-%02d", sysid,tptr->tm_year, tptr->tm_mon+1, tptr->tm_mday);
   put_str(1, 20, tmp_buf);
       

   sprintf(tmp_buf,"TIME: %02d:%02d:%02d   Tot_Count: %06d   Err_Count: %06d", 
	   tptr->tm_hour, tptr->tm_min, tptr->tm_sec, Tot_Count, Err_Count);
   put_str(2, 10, tmp_buf); 
   put_str(3,  0, "BMS: ");
   put_str(5,  0, "OUT1:");
   put_str(7,  0, "IN1 :");
   put_str(8,  0, "IN2 :");
   put_str(10, 0, "OUT2:");
   put_str(23, 0, "MESSAGE:");
   
   put_str(12, 25, "TIMER PROCEDURE TABLE");
   put_str(13, 25, "---------------------");
	      
   if ((ftr = fopen(ACTION_FILE, "r")) == NULL)
      put_str(23, 10, "EMPTY ACTION FILE !");
   else
    { while (fgets(tmp_buf, 80, ftr) != NULL)
       { if (tmp_buf[0] != '*')
	 {  /* put_str(15+Tot_Act, 5, tmp_buf); */
	    sscanf(tmp_buf, "%s", act_slot[Tot_Act].time);
            strcpy(act_slot[Tot_Act].command, &tmp_buf[6]);
	    tmp_buf[2] = 0;
	    put_str(14+Tot_Act, 5, act_slot[Tot_Act].time);
	    put_str(14+Tot_Act, 20, act_slot[Tot_Act].command);
	    Tot_Act++;
	    if (tptr->tm_hour > atoi(tmp_buf) )
		Cur_Act = Tot_Act;                    
	  }                                                       
       }
       put_str(14+Cur_Act, 1, "-->");
    }
   fclose(ftr);
}

void proc_act()  
{  time_t clock;
   struct tm *tptr;
   int hh,mm;
   int i, act_time;

   time(&clock);
   tptr = localtime(&clock);
   sprintf(tmp_buf,"TIME: %02d:%02d:%02d   Tot_Count: %06d   Err_Count: %06d", 
	   tptr->tm_hour, tptr->tm_min, tptr->tm_sec, Tot_Count, Err_Count);
   put_str(2, 10, tmp_buf); 
   cur_time = 60*tptr->tm_hour + tptr->tm_min;
   if (pre_time < cur_time)
      pre_time = cur_time;
   else
      return;
   for (i=Cur_Act; i<Tot_Act; i++)   
       { sscanf(act_slot[i].time, "%02d:%02d", &hh, &mm);
	 act_time = 60 * hh + mm;
	 if (act_time <= cur_time)
	  { system(act_slot[i].command);
            put_str(23, 10, act_slot[i].command);
	    Cur_Act++;
	    put_str(14+Cur_Act-1, 1, "   ");
	    put_str(14+Cur_Act, 1, "-->");
	  } 
	 else
	  return;
     }
 }         
	    
void sync_hook() 
 { com_flush_port();
   memset(out_buf, '\0', 700);
   out_buf[0]=STX;
   out_buf[1]=SYN;
   out_buf[2]=check_sum(out_buf);
   out_buf[3]=ETX;
   put_str(23, 10, "Sync hook .......");
   while (!com_write_port_time(out_buf, strlen(out_buf), TIME_OUT))
      put_str(23, 10, "Sync data fail !");
   put_str(23, 10, "Sync data success !");
   sleep(15);
 }

int ack_hook( char ret_code)
 { memset(out_buf, '\0', 700);
   out_buf[0]=STX;
   out_buf[1]=ACK;
   sprintf(&out_buf[2], "%02d", seq_no);
   out_buf[4]=ret_code;
   out_buf[5]=check_sum(out_buf);
   out_buf[6]=ETX;
   put_str(23, 10, "ACK HOOK ..........");
   while (try_num<MAX_TRY && !com_write_port_time(out_buf, strlen(out_buf), TIME_OUT))
    { put_str(23, 10, "ACK HOOK fail !");
      try_num++;
    }
   if (try_num == 3)
      return 0;
   else
      return 1;    
 }   

int  com_open_port(device)
 char *device;
{
  /*  Port_Fd = open(device, O_RDWR | O_NDELAY);        */
   Port_Fd = open(device, O_RDWR);      
   if (Port_Fd < 0)
      return 0;
   com_init_port(Port_Fd);
   return 1;
}

int com_close_port(void)
{
   /* reset port */
   ioctl(Port_Fd, TCSETA, &Tsaved);
   close(Port_Fd);
}

int  com_init_port(fd)
int fd;
{
   struct termio tnew;

   ioctl(fd, TCGETA, &tnew);

   /* save for restore when close port */  
   Tsaved = tnew;

   tnew.c_iflag = 0;
   tnew.c_oflag = 0;
   tnew.c_lflag = 0;
   
   tnew.c_cflag = 0;
   tnew.c_cflag |= B9600 | CS8 | CREAD | CLOCAL;
   tnew.c_cc[VMIN] = 1;  /* valid for 1 character */
   tnew.c_cc[VTIME]= 1;
   ioctl(fd, TCSETA, &tnew);
   com_flush_port();
}

void com_flush_port(void)
{
    char ch;
   ioctl(Port_Fd,TCFLSH,2);
}

int com_read_pack_time(str, timeout)
 short timeout;
 char  *str;
{
   int i, j, pack_flag;
   long initial, current;

   initial = time(0);
   pack_flag = j = 0;
   do {
      i = 0;
      alarm(timeout);
      i = read(Port_Fd, &str[j], 1);
      current = time(0);
      if (i>0)
       { /* sprintf(tmp_buf,"Receive:[%02X %c] i=%2d",str[j], str[j], i); 
            put_str(j, 20, tmp_buf);  */
         if (pack_flag == 0 )
          { if (str[j] == STX)
             { j = 1;
               pack_flag = 1;
             } 
          }
         else 
          { if (str[j] == ETX)
               pack_flag = 2;
            j++;
          }
        }
   } while (pack_flag!=2 && (current - initial) < timeout);
   alarm(0);

   if (pack_flag == 2)
    { memset(tmp_buf, '\0', 151);
      memcpy(tmp_buf, str, 150);
      if (stage==1)
         put_str(7, 5, tmp_buf);
      else
         put_str(8, 5, tmp_buf);
      in_len = j;
      return j;
    }
   return 0;
}

int com_write_port_time(str, num, timeout)
 short num, timeout;
 char  *str;
{  int i = 0, j = 0, k, n = 0;
   long initial, current;

   k = num;
   initial = time(0);
   memset(tmp_buf, '\0', 151);
   memcpy(tmp_buf, str, 150);
   if (stage==1)
      put_str(5, 5, tmp_buf);
   else
      put_str(10, 5, tmp_buf);
   do {
      i = 0;
      i = write(Port_Fd, &str[j], k);
      current = time(0);
      if (i)
 initial = current; 
      k -= i;
      j += i;
   } while (j < num && (current - initial) < timeout);

   if (j == num)
      return 1;

   return 0;
}

/*** define the function checksum() ***/
 char check_sum(bmsdata)
 char *bmsdata;
{
   int i;
    char sum;
   i=1;
   sum=bmsdata[0];
   while ((bmsdata[i]!='\0')&&(bmsdata[i]!='\n')){
      sum = sum ^ bmsdata[i];
      i++;
   }
   return(sum);
}

void put_str(int row, int col, char *str)
 { int i;
   char disp[162];

   strcpy(disp,str); 
 /*  for (i=0; i<strlen(disp); i++)
     if (disp[i]<20)
        disp[i]= ' ';  */
    move(row, col);
    addstr(disp);
    refresh();
    return;
  }   



void sql_error(msg) 
char *msg;
{ 
    char err_msg[700];
    int buf_len, msg_len;

    EXEC SQL WHENEVER SQLERROR CONTINUE;

    printf("\n%s\n", msg);

/* Call sqlglm() to get the complete text of the
 * error message.
 */
    buf_len = sizeof (err_msg);
    sqlglm(err_msg, &buf_len, &msg_len);
    printf("%.*s\n", msg_len, err_msg);

    EXEC SQL ROLLBACK RELEASE;
    exit(1);
}


void alarm_handle()
 { put_str(23, 10, "Alarm Time-out!                                         ");
 } 

void quit_handle()
 { put_str(23, 10, "User Abort, Quit Application !                          ");
   system("stty sane");
   EXEC SQL COMMIT WORK RELEASE; 
   exit(1);
 } 
