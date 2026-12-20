shader_type spatial;
render_mode cull_disabled;
varying vec2 coord;
void vertex(){
	coord=(MODEL_MATRIX*vec4(VERTEX,1.0)).xz;
}
float h(vec2 p){
	vec3 q=fract(p.xyx*vec3(.1031,.1030,.0973));
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
void fragment(){
	vec2 p=floor(coord*32.)/32.;
	float r=h(p);
	float grit=h(floor(p*5.));
	float a=length(p);
	float road=min(abs(p.y),abs(p.x));
	float edge=min(min(road-1.28,a-3.18),min(abs(abs(p.x)-6.0)-1.15,abs(p.y-5.)-1.05));
	vec2 b=p*vec2(2.0,3.4);
	b.x+=mod(floor(b.y),2.0)*.5;
	vec2 f=abs(fract(b)-.5);
	float mortar=step(.48,max(f.x,f.y*.94)+.19*min(f.x,f.y)*min(f.x,f.y)+.055*(r-.5));
	vec3 stone=mix(vec3(.128,.108,.147),vec3(.29,.242,.25),h(floor(b)))+vec3(.034)*grit;
	stone+=.067*step(fract(b.y),.16);
	stone*=1.-mortar*.53;
	if(abs(a-2.92)<.075 || abs(a-2.62)<.036){stone=vec3(.48,.302,.123);}
	vec3 grass=mix(vec3(.018,.061,.052),vec3(.071,.168,.094),grit*.45+h(floor(p*1.7))*.55);
	grass+=vec3(.035,.072,.037)*step(.87,r);
	if(r>.988&&grit>.68){grass=vec3(.64,.36,.16);}
	ALBEDO=mix(stone,grass,step(.0,edge+.48*(grit-.5)+.08*r));
}
