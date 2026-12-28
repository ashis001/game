shader_type sky;
// Dawn with drawn-in clouds; "dark" rises when the chariot comes.
uniform float dark = 0.0; uniform vec3 sun = vec3(0.5,0.25,-0.8);
float hash(vec2 p){ return fract(sin(dot(p, vec2(127.1,311.7)))*43758.5453); }
float n2(vec2 p){ vec2 i=floor(p), f=fract(p); f=f*f*(3.0-2.0*f); return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y); }
float fbm(vec2 p){ float a=0.5,s=0.0; for(int i=0;i<5;i++){ s+=a*n2(p); p=p*2.03+vec2(3.1,1.7); a*=0.5; } return s; }
void sky(){
	vec3 d = EYEDIR; float y = max(d.y, 0.0); float s = max(dot(d, normalize(sun)), 0.0);
	vec3 col = mix(vec3(0.50,0.72,0.88), vec3(0.20,0.47,0.82), smoothstep(0.0,0.22,y)); col = mix(col, vec3(0.03,0.16,0.56), smoothstep(0.15,0.75,y));
	col += vec3(1.0,0.78,0.50) * pow(s, 8.0) * 0.35 + vec3(1.0,0.85,0.6) * pow(s, 900.0) * 6.0;
	vec2 q = d.xz / (y + 0.16) * 1.1; float c = fbm(q + vec2(TIME*0.006,0.0)); float m = smoothstep(0.46 - dark*0.22, 0.78, c) * smoothstep(0.01,0.16,y);
	vec3 cc = mix(vec3(0.96,0.92,0.87), vec3(0.62,0.66,0.72), smoothstep(0.5,0.85,c)); cc += vec3(0.35,0.25,0.14)*pow(s,5.0);
	col = mix(col, cc, m*0.85); vec3 dk = mix(vec3(0.30,0.27,0.29), vec3(0.05,0.065,0.10), smoothstep(0.0,0.35,y)) * (0.6 + c*0.8); COLOR = mix(col, dk, dark*0.94);
}
