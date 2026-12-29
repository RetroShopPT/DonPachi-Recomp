#ifndef DONPACHI_MAC_PACE_H
#define DONPACHI_MAC_PACE_H
#include <stdlib.h>
#include <stdint.h>
#include <stdbool.h>

/* Zero leaves the current driver policy intact when no refresh rate is known. */
static inline unsigned dp_depth(int hz, bool sync)
{
    return hz <= 0 ? 0u : (sync && hz >= 90 ? 3u : 2u);
}

/* Timestamps are CPU-side completion of SDL_RenderPresent, not scanout.
   Include only adjacent unpaused real-time frames from the same display. */
enum { DP_INTERVALS = 240 };
typedef struct {
    uint64_t previous, ticks[DP_INTERVALS];
    unsigned count;
    bool started;
} dp_clock;
typedef struct { double median, p95, p99, worst; } dp_summary;

static inline void dp_reset(dp_clock *clock)
{
    clock->started = false;
    clock->count = 0;
}
static inline int dp_order(const void *left, const void *right)
{
    uint64_t a = *(const uint64_t *)left, b = *(const uint64_t *)right;
    return (a > b) - (a < b);
}
static inline bool dp_sample(dp_clock *clock, uint64_t now, uint64_t frequency, dp_summary *result)
{
    if (!frequency) {
        dp_reset(clock);
        return false;
    }
    if (!clock->started || now < clock->previous) {
        dp_reset(clock);
        clock->started = true;
        clock->previous = now;
        return false;
    }
    clock->ticks[clock->count++] = now - clock->previous;
    clock->previous = now;
    if (clock->count < DP_INTERVALS)
        return false;
    clock->count = 0;
    uint64_t *v = clock->ticks;
    qsort(v, DP_INTERVALS, sizeof(*v), dp_order);
    const double ms = 1000.0 / (double)frequency;
    result->median = (0.5 * (double)v[119] + 0.5 * (double)v[120]) * ms;
    result->p95 = v[227] * ms;
    result->p99 = v[237] * ms;
    result->worst = v[239] * ms;
    return true;
}
#endif
