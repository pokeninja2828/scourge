shader_type spatial;
render_mode cull_disabled;
uniform int zone;
varying vec3 p;
void vertex(){p=VERTEX;}
float hash(vec2 q){
	vec3 v=fract(q.xyx*vec3(.1031,.1030,.0973));
	v+=dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
float noise(vec2 q){
	vec2 u=floor(q);
	vec2 f=smoothstep(vec2(0.),vec2(1.),fract(q));
	return mix(mix(hash(u),hash(u+vec2(1.,0.)),f.x),mix(hash(u+vec2(0.,1.)),hash(u+1.),f.x),f.y);
}
void fragment(){
	vec2 q=floor(p.xz*30.)/30.;
	float grit=hash(q);
	float cloud=noise(q*1.15)*.58+noise(q*4.1)*.27+grit*.15;
	vec3 c=COLOR.rgb;
	float r=length(mod(q,10.)-vec2(5.));
	float grain=floor(cloud*8.)/8.;
	vec3 tint=vec3(.085,.042,.129);
	if(zone==1)tint=vec3(.55,.263,.089);
	if(zone==2)tint=vec3(.32,.61,.72);
	if(zone==3)tint=vec3(.076,.193,.035);
	if(zone==4)tint=vec3(.147,.043,.078);
	if(abs(p.y)<.001){
		c*=.6+.64*grain;
		c=mix(c,tint,step(.58,cloud)*.5);
		if(zone==1)c*=.91+.17*step(.6,sin(q.x*6.+q.y*3.+cloud));
		if(zone==3)c=mix(c,vec3(.12,.24,.051),step(.6,grit)*.34);
		if(zone==2)c=mix(c,vec3(.64,.83,.85),step(.66,cloud)*.55);
		if(abs(r-1.25)<.045||abs(r-1.53)<.036)c=mix(c,vec3(.61,.41,.23),.55);
		if(abs(cloud-.384)<.012)c*=.59;
	}else{c*=.76+grain*.47;}
	ALBEDO=c;
}
