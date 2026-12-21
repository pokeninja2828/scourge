shader_type spatial;
global uniform float scorge_day;
render_mode unshaded, cull_disabled;
uniform int look;
uniform int zone;
uniform vec3 mist : source_color;

float hash(vec2 p) {
	return fract(sin(dot(mod(p, 128.0),vec2(17.23,57.61)))*4288.253);
}
float cloud(vec2 p) {
	vec2 cell = floor(p);
	vec2 blend = smoothstep(vec2(0.),vec2(1.),fract(p));
	return mix(mix(hash(cell),hash(cell+vec2(1.,0.)),blend.x),
	mix(hash(cell+vec2(0.,1.)),hash(cell+1.),blend.x),blend.y);
}
void fragment(){
	vec2 uv = SCREEN_UV*vec2(1.78,1.);
		vec2 coord = floor(uv*340.)/340.;
		vec2 drift = coord*4.+vec2(TIME*.030,0.);
		float haze = cloud(drift)*.6 + cloud(drift*2.3)*.26 + cloud(drift*6.)*.14;
		vec3 col = vec3(.024,.025,.060)+mist*(.035+floor(haze*9.)*.026);
		vec2 speck = coord*12.+vec2(.0,TIME*.12);
		float star = step(.73,hash(floor(speck)))*step(length(fract(speck)-.5),.028);
		col += mist*star*(.42+.33*sin(TIME*1.9+speck.x*5.));
		if(look==1){
			float curtain=coord.y*5.+cloud(coord*vec2(4.,1.)+TIME*.07)*2.+.5*sin(coord.x*7.+TIME*.32);
			float glow=pow(max(0.,sin(curtain)),5.);
			col+=mist*(.05+glow*(zone==2?.26:.14))*haze;
			col+=vec3(.15,.04,.17)*glow*float(zone==2);
		}else if(look==2){
			vec2 flow=coord*vec2(5.,9.)+vec2(.055*TIME,0.);
			float field=cloud(flow+2.*haze);
			float rings=step(.92,cos(field*23.+TIME*.38));
			col+=mist*(.12*field+.07*rings);
			vec2 dust=coord*23.+vec2(.2,.38)*TIME;
			col+=mist*step(.83,hash(floor(dust)))*step(length(fract(dust)-.5),.059);
		}
		ALBEDO = col*(.82+.47*scorge_day)+vec3(.09,.08,.066)*scorge_day;
}
