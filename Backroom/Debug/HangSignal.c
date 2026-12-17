#include "HangSignal.h"

#ifdef DEBUG

#include <errno.h>
#include <sys/ucontext.h>
#include <execinfo.h>
#include <fcntl.h>
#include <poll.h>
#include <signal.h>
#include <string.h>
#include <unistd.h>

#define AMR_HANG_FRAMES 128

static void *amr_hang_frames[AMR_HANG_FRAMES];
static volatile sig_atomic_t amr_hang_count;
static int amr_hang_pipe[2] = {-1, -1};

static void amr_hang_handler(int sig, siginfo_t *info, void *context) {
    (void)sig;
    (void)info;
    int saved = errno;
    int count = backtrace(amr_hang_frames, AMR_HANG_FRAMES);
#if defined(__APPLE__) && defined(__arm64__)
    void *stopped = (void *)__darwin_arm_thread_state64_get_pc(((ucontext_t *)context)->uc_mcontext->__ss);
#elif defined(__APPLE__) && defined(__x86_64__)
    void *stopped = (void *)((ucontext_t *)context)->uc_mcontext->__ss.__rip;
#else
    void *stopped = NULL;
    (void)context;
#endif
    if (stopped && count >= 2) {
        amr_hang_frames[0] = stopped;
        for (int i = 2; i < count; i++) amr_hang_frames[i - 1] = amr_hang_frames[i];
        count -= 1;
    }
    amr_hang_count = count;
    char landed = 1;
    (void)write(amr_hang_pipe[1], &landed, 1);
    errno = saved;
}

int amr_hang_signal_install(void) {
    if (amr_hang_pipe[0] >= 0) return 0;
    int ends[2];
    if (pipe(ends) != 0) return -1;
    for (int i = 0; i < 2; i++) {
        fcntl(ends[i], F_SETFL, fcntl(ends[i], F_GETFL) | O_NONBLOCK);
        fcntl(ends[i], F_SETFD, FD_CLOEXEC);
    }
    void *warm[1];
    (void)backtrace(warm, 1);
    amr_hang_pipe[0] = ends[0];
    amr_hang_pipe[1] = ends[1];
    struct sigaction action;
    memset(&action, 0, sizeof action);
    action.sa_sigaction = amr_hang_handler;
    sigemptyset(&action.sa_mask);
    action.sa_flags = SA_RESTART | SA_SIGINFO;
    return sigaction(SIGUSR1, &action, NULL);
}

int amr_hang_signal_capture(pthread_t thread, void **frames, int capacity, int milliseconds) {
    if (amr_hang_pipe[0] < 0 || capacity <= 0) return 0;
    char landed;
    while (read(amr_hang_pipe[0], &landed, 1) == 1) {}
    amr_hang_count = 0;
    if (pthread_kill(thread, SIGUSR1) != 0) return 0;
    struct pollfd ready = {.fd = amr_hang_pipe[0], .events = POLLIN};
    int polled;
    do {
        polled = poll(&ready, 1, milliseconds);
    } while (polled < 0 && errno == EINTR);
    if (polled <= 0 || read(amr_hang_pipe[0], &landed, 1) != 1) return 0;
    int count = amr_hang_count;
    if (count > capacity) count = capacity;
    memcpy(frames, amr_hang_frames, (size_t)count * sizeof(void *));
    return count;
}

#endif
