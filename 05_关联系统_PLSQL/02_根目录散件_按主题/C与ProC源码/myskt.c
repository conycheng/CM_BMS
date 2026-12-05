/* Copyright (c) 1992-2004 China Motion IT Ltd. All rights reserved. */
#include <stdio.h>
#include <sys/socket.h>
#include <sys/types.h>
#include <netinet/in.h>
#include <netdb.h>
#include <signal.h>
#include "mupp.h"

#define DATA "Half a league, half a league..."

main()
{
	int sock, length;
	struct sockaddr_in server;
	char buff[1024];
	int rval, i, msgsock;

	sock=socket(AF_INET, SOCK_STREAM, 0);
	if (sock < 0) {
		perror("opening stream socket");
		exit(1);
	}
	server.sin_family = AF_INET;
	server.sin_addr.s_addr = INADDR_ANY;
	//server.sin_port = 6063; /*==>44823*/
	server.sin_port = 6062; /*==>44567*/
	if (bind(sock,&server, sizeof(server))) {
		perror("binding stream socket");
		exit(1);
	}
	length = sizeof(server);
	if (getsockname(sock,&server,&length)) {
		perror("getting socket name");
		exit(1);
	}
	printf("socket has port #%d\n", ntohs(server.sin_port));
	signal(SIGCLD, SIG_IGN);
	listen(sock,5);
	for(;;) {
		int len=sizeof(struct sockaddr_in);
		msgsock=accept(sock,&server,&len);
		if (msgsock == -1) {
			perror("accept");
			continue;
		}
		if (fork()==0) {
			 close(sock);
			 do {
                        	bzero(buff,sizeof(buff));
                        	if ((rval=read(msgsock,buff,sizeof(buff)))<0) {
                        		perror("reading stream socket");
                        	}
                        	i = 0;
                        	if (rval == 0)
                                printf("ending connection\n");
                        	else {
                                mupp_tran(buff);
                                write(msgsock,"Completed",9);
                            }
                	} while (rval != 0); 
			exit(0) ;
		}
		close(msgsock);
	}
}
