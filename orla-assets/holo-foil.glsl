precision mediump float;
/** @resolution */
uniform vec2 u_resolution;
/** @time */
uniform float u_time;
/** @mouse */
uniform vec2 u_mouse;
/**
 * @label Image
 */
uniform sampler2D u_image;
/**
 * @label Intensity
 * @default 0.5
 * @range 0, 1.5
 */
uniform float u_intensity;
/**
 * @label Sparkle
 * @default 0.3
 * @range 0, 1
 */
uniform float u_sparkle;
/**
 * @label Band width
 * @default 0.45
 * @range 0.05, 2
 */
uniform float u_band;
/**
 * @label Tint
 * @color
 * @default #ffffff
 */
uniform vec3 u_tint;
/**
 * @label Glare
 * @default 0.4
 * @range 0, 1
 */
uniform float u_glare;
/**
 * @label Cosmos
 * @default 0
 * @range 0, 1
 */
uniform float u_cosmos;
/**
 * @label Protect center
 * @default 0
 * @range 0, 1
 */
uniform float u_center;
float hash(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.5453);}
void main(){
  vec2 uv=gl_FragCoord.xy/u_resolution;
  vec4 src=texture2D(u_image,uv);
  vec2 m=u_mouse/u_resolution;
  if(length(u_mouse)<1.0) m=vec2(0.3,0.75);
  float t=u_time*0.08;
  float d=(uv.x*0.9+uv.y*1.3)-(m.x*0.8+m.y*0.6)+t;
  vec3 rb=0.5+0.5*cos(6.2831*(d/u_band+vec3(0.0,0.33,0.67)));
  rb=mix(rb,rb*u_tint*1.4,0.55);
  float l=dot(src.rgb/max(src.a,0.001),vec3(0.299,0.587,0.114));
  float cm=0.0;
  for(int s=0;s<3;s++){float sz=14.0+float(s)*13.0;vec2 c=floor(gl_FragCoord.xy/sz+float(s)*1.7);vec2 o=vec2(hash(c+float(s)),hash(c+9.1+float(s)))*0.5+0.25;float r=0.12+0.3*hash(c+4.3);float dd2=length(fract(gl_FragCoord.xy/sz+float(s)*1.7)-o);float disc=smoothstep(r,r-0.06,dd2);float ring=smoothstep(0.04,0.0,abs(dd2-r*1.3));cm=max(cm,step(0.45,hash(c+2.2))*max(disc*0.85,ring));}
  float mask=mix(1.0,0.15+cm,u_cosmos);
  float cd=length((uv-vec2(0.5,0.58))*vec2(1.0,0.8));
  mask*=mix(1.0,smoothstep(0.18,0.5,cd),u_center);
  float k=u_intensity*(0.35+0.65*l)*mask;
  vec3 base=src.rgb/max(src.a,0.001);
  vec3 col=1.0-(1.0-base)*(1.0-clamp(rb*k,0.0,1.0));
  float g=exp(-5.0*distance(uv,m));
  col+=vec3(g*u_glare*u_intensity);
  vec2 cell=floor(gl_FragCoord.xy/9.0);
  float h=hash(cell);
  vec2 off=vec2(hash(cell+3.1),hash(cell+7.7))*0.6+0.2;
  float dd=length(fract(gl_FragCoord.xy/9.0)-off);
  float shape=smoothstep(0.32,0.0,dd);
  float tw=0.5+0.5*sin(u_time*2.5+h*60.0+d*12.0);
  float sp=step(1.0-0.05*u_sparkle,h)*tw*shape*smoothstep(0.3,1.0,rb.g+rb.b*0.5);
  col+=vec3(sp*u_sparkle*1.6)*u_tint;
  gl_FragColor=vec4(clamp(col,0.0,1.0)*src.a,src.a);
}