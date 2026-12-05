/* Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved. */
#include <stdio.h>
#include <rpc/rpc.h>
#include "data.h"

main(int argc, char *argv[])
 { CLIENT *c1;
   char *server;
   char *msg;
   char **result;
   server = argv[1];
   msg    = argv[2];
   printf("Server name: %s  msg:%s\n", server, msg);
   if ((c1 = clnt_create(server, DATA_PRG, DATA_VERS, "tcp"))==NULL)
    { clnt_pcreateerror(server);
      exit(1);
    }
   printf("Before call function\n");
   result = return_str_1(&msg, c1);
   printf("After call result: %s\n", *result);
   if (result == NULL)
    { clnt_perror(c1, server);
      exit(2);
    }
//   printf("Recieve Messsage: %s\n", result);
   exit(0);
 }
