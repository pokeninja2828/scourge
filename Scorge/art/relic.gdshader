shader_type spatial;
render_mode specular_disabled;
uniform vec3 dye=vec3(1.);
uniform bool masonry=false;
varying vec3 c;
varying vec3 p;
void vertex(){
 c=COLOR.rgb;
 p=VERTEX*(masonry?36.:2.64);
}
float hash(vec3 v){v=fract(v*.1031);v+=dot(v,v.yzx+33.33);return fract((v.x+v.y)*v.z);}
void fragment(){
 vec3 n=normalize(NORMAL);
 float d=abs(dot(n,VIEW));
 float a=hash(floor(p));
 float b=hash(floor(p*.27));
 vec3 base=c*(1.+(a-.5)*.29+(b-.5)*.24);
 if(masonry){
  float r=hash(floor(p*.09));
  base*=.49+.33*r;
  base*=1.-.59*step(.8,b)*step(.46,a);
  base+=vec3(.036,.029,.012)*step(.69,r)*step(.55,b);
 }else{
  base*=.74+.28*step(.3,n.y);
  base+=vec3(.14,.15,.17)*step(.88,n.y)*step(.47,c.b);
 }
 ALBEDO=mix(vec3(.029,.024,.042),base,smoothstep(.06,.29,d))*dye;
 EMISSION=ALBEDO*(masonry?.045:.235)+base*step(.84,c.b)*step(.78,c.g)*.6;
}
