shader_type spatial;
render_mode unshaded;
uniform vec3 dye = vec3(1.);
varying vec3 pigment;
varying vec3 grain_coord;

// Local coordinates keep the grain attached to each animated piece.
void vertex(){
	pigment=COLOR.rgb;
	float scale=length(MODEL_MATRIX[0].xyz);
	grain_coord=VERTEX*(scale>.45 ? 21. : 2.65);
}
float hash(vec3 q){
	q=fract(q*vec3(.1031,.1030,.0973));
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
void fragment(){
	vec3 c=pigment;
	float high=max(c.r,max(c.g,c.b));
	float edge=1.-clamp(dot(normalize(NORMAL),VIEW),0.,1.);
	float visible=1.-smoothstep(.65,2.4,length(fwidth(grain_coord)));
	float grain=hash(floor(grain_coord));
	float stain=hash(floor(grain_coord*.29));
	float luma=dot(c,vec3(.28,.55,.17));
	float accent=smoothstep(.66,1.,high);
	vec3 coat=mix(vec3(luma),c,.83+.17*accent);
	coat*=mix(vec3(.73,.8,.94),vec3(1.06,.98,.86),smoothstep(.15,.91,luma));
	coat+=vec3(.013,.017,.039)*(1.-luma);
	coat*=1.+visible*((grain-.5)*.115+(.5-stain)*.082);
	coat+=vec3(.11,.13,.15)*visible*step(.954,grain)*step(.54,stain)*luma;
	coat+=vec3(.17,.245,.31)*edge*edge*(.36+luma);
	ALBEDO=mix(coat,c,accent*.68)*dye;
}
