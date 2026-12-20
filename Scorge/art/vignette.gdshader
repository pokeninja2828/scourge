shader_type canvas_item;
void fragment(){
	float dist = length((UV-.5)*vec2(1.16,1.));
	COLOR = vec4(.035,.022,.080,smoothstep(.22,.82,dist)*.70);
}
