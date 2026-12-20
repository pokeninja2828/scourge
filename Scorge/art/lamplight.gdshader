shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
uniform vec3 hue;
void vertex(){
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
void fragment(){
	float d=length(UV-.5)*2.;
	float phase=TIME*4.1+MODEL_MATRIX[3].x;
	float flame=.93+.06*sin(phase)+.035*sin(phase*2.73);
	ALBEDO=hue;
	ALPHA=flame*(.39*pow(max(0.,1.-d),3.)+.26*exp(-d*d*55.));
}
