shader_type canvas_item;
render_mode unshaded;
uniform float phase=0.;
uniform float strength=0.;
void fragment(){
	vec2 p=UV-.5;
	float r=length(p*vec2(1.34,1.55));
	vec3 c=vec3(.015,.018,.04);
	float haze=max(0.,1.-r*1.63);
	c+=vec3(.047,.053,.091)*haze*haze;
	float dust=fract(52.982*fract(dot(floor(FRAGCOORD.xy),vec2(.06711,.005837))));
	float fog=sin(21.*p.x+7.*p.y+phase*.46)*cos(18.*p.y+phase*.26);
	c+=vec3(.032,.061,.069)*haze*(.54+.35*fog);
	c+=vec3(.04,.21,.19)*exp(-length((p+vec2(0.,.159))*vec2(1.8,1.))*11.);
	COLOR=vec4(c*strength+(.006*dust),COLOR.a);
}
