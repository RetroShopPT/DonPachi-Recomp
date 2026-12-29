/* Standalone regression test, with no SDL or ROM dependency.
   cc -std=c11 -O2 -Wall -Wextra -Werror macos/pace_test.c -o pace_test && ./pace_test */
#ifdef NDEBUG
#undef NDEBUG
#endif
#include "pace.h"
#include <assert.h>
#include <stdio.h>
int main(void)
{
    for (int v=0; v<=1; v++)
        for (int hz=-2; hz<=360; hz++)
            assert(dp_depth(hz,v) == (hz<=0 ? 0 : v && hz>=90 ? 3 : 2));
    dp_clock c={0};
    dp_summary r={0};
    uint64_t now=0;
    assert(!dp_sample(&c,0,1000,&r));
    for (unsigned i=0; i<240; ++i)
        assert(dp_sample(&c,now += 240-i,1000,&r) == (i==239));
    assert(r.median==120.5 && r.p95==228 && r.p99==238 && r.worst==240);
    for (unsigned i=0; i<240; ++i)
        assert(dp_sample(&c,now += 125,1000000,&r) == (i==239));
    assert(r.median==0.125 && r.p99==0.125);
    assert(!dp_sample(&c,now+1,1000,&r));
    dp_reset(&c);
    assert(!dp_sample(&c,now+50000,1000,&r) && !c.count);
    assert(!dp_sample(&c,12,1000,&r) && !c.count);
    assert(!dp_sample(&c,15,0,&r) && !c.started);
    puts("726 queue cases + rollover, percentile, pause and bad clock tests passed");
}
