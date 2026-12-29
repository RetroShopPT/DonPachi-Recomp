#import <QuartzCore/CAMetalLayer.h>
#include <SDL.h>
#include "pace.h"

/* Called on the SDL main thread only. Reacquire the layer after display changes. */
void dp_apply_metal(SDL_Window *window, SDL_Renderer *renderer, bool vsync, bool diagnostics)
{
    SDL_RendererInfo info;
    SDL_DisplayMode mode;
    const char *keep = SDL_getenv("DONPACHI_DEFAULT_QUEUE");
    if (!window || !renderer || (keep && SDL_strcmp(keep, "1") == 0) ||
        SDL_GetRendererInfo(renderer, &info) || !info.name || SDL_strcmp(info.name, "metal"))
        return;
    int display = SDL_GetWindowDisplayIndex(window);
    if (display < 0 || SDL_GetCurrentDisplayMode(display, &mode))
        return;
    unsigned depth = dp_depth(mode.refresh_rate, vsync);
    if (!depth)
        return;
    CAMetalLayer *layer = (__bridge CAMetalLayer *)SDL_RenderGetMetalLayer(renderer);
    if (!layer || ![layer respondsToSelector:@selector(setMaximumDrawableCount:)])
        return;
    if (layer.maximumDrawableCount != depth)
        layer.maximumDrawableCount = depth;
    if (diagnostics)
        SDL_Log("Metal display %d Hz, vsync %d, drawables %u", mode.refresh_rate, vsync,
            (unsigned)layer.maximumDrawableCount);
}
