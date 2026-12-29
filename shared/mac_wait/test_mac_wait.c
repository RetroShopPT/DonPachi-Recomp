/* Run on macOS without a window or game files. */
#include "mac_wait.h"
#include <assert.h>
#include <fcntl.h>
#include <stdio.h>
#include <time.h>

int main(void)
{
    UMPFrameTimer t = UMP_FRAME_TIMER_INIT;
    assert(!ump_timer_wait(&t, 0, 1000000));
    assert(!ump_timer_wait(&t, 1, 0));
    assert(!ump_timer_wait(&t, 1, -1));
    assert(!ump_timer_wait(&t, 1, INT64_MAX));
    assert(t.fd == -1);
    ump_timer_reset(&t, 1);
    assert(!ump_timer_wait(&t, 1, 1000000));
    assert(t.fd == -1);
    ump_timer_reset(&t, 0);
    uint64_t start = clock_gettime_nsec_np(CLOCK_UPTIME_RAW);
    for (int i = 0; i < 32; ++i) {
        const int before = t.fd;
        assert(ump_timer_wait(&t, 1, 1000000));
        assert(t.fd >= 0 && (i == 0 || before == t.fd));
    }
    const uint64_t elapsed = clock_gettime_nsec_np(CLOCK_UPTIME_RAW) - start;
    assert(elapsed >= 31000000);
    int fd = t.fd;
    ump_timer_reset(&t, 0);
    assert(t.fd == -1 && fcntl(fd, F_GETFD) == -1);
    /* A valid descriptor which is not an event queue must trigger fallback. */
    t.fd = open("/dev/null", O_RDONLY);
    assert(t.fd >= 0 && !ump_timer_wait(&t, 1, 1000000));
    assert(t.fd == -1 && t.disabled);
    assert(!ump_timer_wait(&t, 1, 1000000));
    ump_timer_reset(&t, 0);
    assert(ump_timer_wait(&t, 1, 1000000));
    ump_timer_reset(&t, 1);
    puts("PASS 32 one-shot waits, reuse, inactivity, invalid waits, fallback and restart");
}
