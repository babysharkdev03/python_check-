#include <stdio.h>
#include <stdlib.h> 
#include <time.h>
#include <string.h> 

#define path "/tmp/python_ver.log"

int main(void)
{
	FILE *fp = popen("python3.9 --version", "r");
	
	if (fp == NULL)
	{	
		fprintf(stderr, "Error: Unable to run command \n");
		return 1; 
	}
	char buffer[128];
	if (fgets(buffer, sizeof(buffer), fp) != NULL)
	{
		//In ra stdout
		printf("Detected Python Version: %s", buffer);
		
		//ghi vào log 
		FILE *log = fopen(path, "w");
		if (log != NULL)
		{
			time_t now = time(NULL); 
			char *timestamp = ctime(&now); 
			timestamp[strcspn(timestamp, "\n")] = 0;  //xóa \n

			fprintf(log, "[%s] Detected Python Version: %s",timestamp, buffer); 
			fclose(log);
		}
	}
	else 
	{
		printf("Error: Python 3.9 not found\n"); 
		pclose(fp);
		return 1; 	
	}

	pclose(fp);
	return 0;	
}
