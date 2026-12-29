#ifndef UMP_METAL_WAIT_H
#define UMP_METAL_WAIT_H
/* macOS only. A single main-thread, one-shot timer per active game.
 * Keep using the port's monotonic clock for the actual frame deadline. */
#include <sys/event.h>
#include <stdint.h>
#include <unistd.h>

typedef struct { int fd, disabled; } UMPFrameTimer;
#define UMP_FRAME_TIMER_INIT { -1, 0 }

static inline void ump_timer_reset(UMPFrameTimer *t, int disabled)
{
    if (t->fd >= 0) close(t->fd);
    t->fd = -1;
    t->disabled = disabled;
}

/* Return zero to use the normal SDL wait for the remaining time. No
 * repeating callback, priority change or timer running between frames. */
static inline int ump_timer_wait(UMPFrameTimer *t, int active, int64_t ns)
{
    if (!active || t->disabled || ns <= 0 || ns > 1000000000) return 0;
    if (t->fd < 0) t->fd = kqueue();
    if (t->fd >= 0) {
        struct kevent add, fired;
        EV_SET(&add, 1, EVFILT_TIMER, EV_ADD | EV_ONESHOT,
               NOTE_NSECONDS | NOTE_CRITICAL, ns, NULL);
        if (kevent(t->fd, &add, 1, &fired, 1, NULL) == 1 &&
            !(fired.flags & EV_ERROR) && fired.filter == EVFILT_TIMER && fired.ident == 1)
            return 1;
    }
    ump_timer_reset(t, 1);
    return 0;
}
#endif
