#ifndef AMR_HANG_SIGNAL_H
#define AMR_HANG_SIGNAL_H

#include <pthread.h>

int amr_hang_signal_install(void);
int amr_hang_signal_capture(pthread_t thread, void **frames, int capacity, int milliseconds);

#endif
