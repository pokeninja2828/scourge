shader_type canvas_item;
global uniform float scorge_day;
void fragment(){
	float dist = length((UV-.5)*vec2(1.16,1.));
	COLOR = vec4(.035,.022,.080,smoothstep(.22,.82,dist)*mix(.8,.32,scorge_day));
}
