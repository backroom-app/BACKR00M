#include "../../../Backroom/Debug/HangSignal.h"

#include <execinfo.h>
#include <signal.h>
#include <stdatomic.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

static atomic_int stuck;
static atomic_int running;

__attribute__((noinline)) void amr_test_stuck_here(void) {
    atomic_store(&running, 1);
    while (atomic_load(&stuck)) {}
}

static void *spin(void *blocked) {
    if (blocked) {
        sigset_t set;
        sigemptyset(&set);
        sigaddset(&set, SIGUSR1);
        pthread_sigmask(SIG_BLOCK, &set, NULL);
    }
    amr_test_stuck_here();
    return NULL;
}

static int shows_stuck_frame(void **frames, int count) {
    char **symbols = backtrace_symbols(frames, count);
    int found = 0;
    for (int i = 0; symbols && i < count; i++) {
        if (strstr(symbols[i], "amr_test_stuck_here")) found = 1;
    }
    free(symbols);
    return found;
}

static pthread_t start(int blocked) {
    pthread_t thread;
    atomic_store(&stuck, 1);
    atomic_store(&running, 0);
    pthread_create(&thread, NULL, spin, blocked ? (void *)1 : NULL);
    while (!atomic_load(&running)) {}
    return thread;
}

static void finish(pthread_t thread) {
    atomic_store(&stuck, 0);
    pthread_join(thread, NULL);
}

int main(void) {
    void *frames[128];
    if (amr_hang_signal_capture(pthread_self(), frames, 128, 100) != 0) {
        puts("FAIL a capture before the handler is installed returned frames");
        return 1;
    }
    if (amr_hang_signal_install() != 0 || amr_hang_signal_install() != 0) {
        puts("FAIL the hang signal handler does not install (twice)");
        return 1;
    }
    for (int round = 0; round < 3; round++) {
        pthread_t thread = start(0);
        int count = amr_hang_signal_capture(thread, frames, 128, 2000);
        finish(thread);
        if (count <= 0 || !shows_stuck_frame(frames, count)) {
            printf("FAIL capture %d of a stuck thread does not show where it is stuck (%d frames)\n", round + 1, count);
            return 1;
        }
    }
    pthread_t thread = start(1);
    struct timespec before, after;
    clock_gettime(CLOCK_MONOTONIC, &before);
    int count = amr_hang_signal_capture(thread, frames, 128, 200);
    clock_gettime(CLOCK_MONOTONIC, &after);
    finish(thread);
    double waited = (double)(after.tv_sec - before.tv_sec) + (double)(after.tv_nsec - before.tv_nsec) / 1e9;
    if (count != 0 || waited > 1.5) {
        printf("FAIL a thread that never takes the signal keeps the watchdog waiting (%d frames, %.2f s)\n", count, waited);
        return 1;
    }
    thread = start(0);
    count = amr_hang_signal_capture(thread, frames, 128, 2000);
    finish(thread);
    if (count <= 0 || !shows_stuck_frame(frames, count)) {
        puts("FAIL a capture after one that timed out does not show where the thread is stuck");
        return 1;
    }
    puts("hang-signal: ok");
    return 0;
}
