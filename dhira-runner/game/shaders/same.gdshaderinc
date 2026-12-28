// The browser renderer (Compatibility) neither turns pictures into light values nor turns light back into screen values. These two do it, so that phone, computer and browser show the same colours.
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
vec3 pic(vec3 c) { return c * (c * (c * 0.305306011 + 0.682171111) + 0.012522878); }
vec3 seen(vec3 c) { return max(1.055 * pow(max(c, vec3(0.0)), vec3(0.4166667)) - 0.055, vec3(0.0)); }
#else
vec3 pic(vec3 c) { return c; }
vec3 seen(vec3 c) { return c; }
#endif
