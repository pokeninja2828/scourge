shader_type spatial;
global uniform float scorge_day;
render_mode cull_disabled;
varying vec2 coord;
void vertex(){
	coord=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
float h(vec2 p){
	vec3 q=fract(p.xyx*vec3(.1031,.1030,.0973));
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
void fragment(){
	vec2 p=floor(coord*28.)/28.;
	float r=h(p), grit=h(floor(p*5.));
	float a=length(p+vec2(0.,.68));
	float road=min(abs(abs(p.y)-4.),abs(p.y-12.));
	float crossroad=min(abs(abs(p.x)-5.),abs(abs(p.x)-15.));
	float edge=min(min(road-1.49,crossroad-1.34),min(a-4.1,abs(p.x)-1.54));
	if(abs(p.y+6.)<2.18 || abs(p.y-1.95)<1.75 || (p.y>8.&&p.x>7.&&p.x<13.))edge=min(edge,abs(mod(p.x+5.,10.)-5.)-1.61);
	vec2 b=p*vec2(2.3,3.25);
	b.x+=mod(floor(b.y),2.)*.5;
	vec2 f=abs(fract(b)-.5);
	float line=max(f.x,f.y)+.27*min(f.x,f.y)*min(f.x,f.y)+.04*(r-.5);
	vec3 stone=mix(vec3(.15,.139,.184),vec3(.345,.32,.328),h(floor(b)))+.042*grit;
	stone+=.098*step(fract(b.y),.13);
	stone*=1.-step(.471,line)*.42;
	if(abs(a-2.15)<.1||abs(a-1.91)<.033)stone=vec3(.78,.52,.243)*(1.-step(.47,line)*.32);
	vec3 grass=mix(vec3(.035,.096,.085),vec3(.135,.278,.167),grit*.4+h(floor(p*1.6))*.6);
	grass+=vec3(.15,.155,.09)*step(.932,r);
	if(r>.987&&grit>.63)grass=vec3(.96,.72,.28);
	if(abs(edge)<.14)stone=vec3(.58,.49,.39)*(1.-.33*step(.47,line));
	vec3 ground=mix(stone,grass,step(.14,edge+.14*(grit-.5)));
	float wall=max(abs(p.x)-23.72,abs(p.y-1.5)-14.54);
	if(wall>0.){
		float wave=h(floor(vec2(p.x*1.7+TIME*.38,p.y*7.+sin(p.x*2.+TIME)*.7)));
		ground=mix(vec3(.045,.24,.31),vec3(.119,.48,.48),.21*wave+.79*smoothstep(0.,3.,wall));
		if(wave>.954||wall<.14)ground+=vec3(.12,.24,.2);
		if(wall>4.36+.14*grit)ground=grass*.6;
		if(p.y>15.85&&abs(p.x)<1.72)ground=wall<4.6? vec3(.35,.18,.092)*(.65+.42*h(floor(p*vec2(.42,3.7)))):stone;
	}
	// Cool slate setts, pool of reflected light and a broken ward around the well.
	float arc=atan(p.y+.85,p.x+.0001);
	float radius=length(p+vec2(0.,.85));
	float rays=abs(fract(arc*3.81972+.5)-.5);
	if(abs(radius-1.64)<.16 && rays<.087)ground=vec3(.6,.387,.157);
	float spring=exp(-radius*radius*.25);
	float lamps=length(vec2(abs(p.x)-2.9,min(abs(p.y+1.86),abs(p.y-1.76))));
	float lamp=exp(-lamps*lamps*.56);
	ground*=.71+.29*h(floor(p*1.3))+.22*(r-.5)-.42*step(.85,grit)*step(.6,r);
	ground=mix(ground*vec3(.87,.87,.98),ground*vec3(1.11,1.12,1.04)+vec3(.046,.048,.034),scorge_day);
	ALBEDO=ground;
	EMISSION=vec3(.063,.29,.29)*spring+vec3(.255,.112,.03)*lamp+ground*.135;
	
}
