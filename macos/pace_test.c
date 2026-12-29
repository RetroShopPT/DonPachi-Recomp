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
    assert(!dp_sample(&c,++now,1000,&r) && c.count==1);
    assert(!dp_sample(&c,now,1000,&r) && c.count==0);
    assert(!dp_sample(&c,++now,1000,&r) && c.count==1);
    assert(!dp_sample(&c,++now,1000000,&r) && c.count==0);
    for (unsigned i=0; i<2*DP_INTERVALS; ++i)
        assert(dp_sample(&c,now += 125,1000000,&r) == ((i+1)%DP_INTERVALS==0));
    assert(r.median==0.125 && r.p99==0.125);
    assert(!dp_sample(&c,now+1,1000000,&r) && c.count==1);
    dp_reset(&c);
    assert(!dp_sample(&c,now+50000,1000,&r) && !c.count);
    assert(!dp_sample(&c,now+50001,1000,&r) && c.count==1);
    assert(!dp_sample(&c,12,1000,&r) && !c.count);
    assert(!dp_sample(&c,15,0,&r) && !c.started);
    assert(!dp_sample(&c,0,1000,&r) && c.started);
    for (unsigned i=1; i<=DP_INTERVALS; ++i)
        assert(dp_sample(&c,i,1000,&r) == (i==DP_INTERVALS));
    assert(r.median==1 && r.p95==1 && r.p99==1 && r.worst==1);
    puts("PASS 726 queue cases, rollover, percentiles, pauses and clock resets");
}
