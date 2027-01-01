shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
#include "res://inspection/stuff.gdshaderinc"
varying mat3 to_view;
// Repaint the enamel, leaving mud, chips and the original shaded edges.
uniform vec4 paint : source_color = vec4(.73,.2,.26,1.);
uniform vec4 original : source_color = vec4(.3,.5,.7,1.);
uniform bool preserve_trim = false;
uniform sampler2D coachwork : source_color, hint_default_white, filter_linear_mipmap;

float peak(vec3 c) { return max(.01, max(max(c.r,c.g),c.b)); }

// Patterns share the body's coordinates, including the nose and tail.
// The antialiasing width follows the projected size on a phone.
uniform vec3 belt;
uniform int design = 0;
uniform vec4 ink : source_color;
varying vec3 panel;

float fill_edge(float edge, float x, float aa) {
    return 1.0-smoothstep(edge-aa,edge+aa,x);
}

vec3 signwriting(vec3 p,vec3 base) {
    vec3 cream=vec3(1.,.887,.685);
    vec3 navy=vec3(.018,.067,.175);
    vec3 accent=ink.rgb;
    float x=p.z+abs(p.x);
    float y=p.y-belt.x+.88;
    float aa=clamp(fwidth(x)*.36+fwidth(y)*.48,.002,.06);
    float band=abs(y-.88);
    if (design==1) {
        float stripe=fract((x-.62*y)*2.5);
        vec3 post=mix(navy,accent,step(.5,stripe));
        return mix(base,post,fill_edge(.104,band,aa)*fill_edge(.16,abs(fract(stripe*2.)-.5)*.4,aa));
    }
    if (design==2) {
        float check=mod(floor(x*6.)+floor((y-.88)*6.),2.);
        return mix(base,accent,check*fill_edge(.167,band,aa));
    }
    if (design==3) {
        float surf=y-.79-.084*sin(6.4*x);
        return mix(mix(base,cream,fill_edge(.15,abs(surf),aa)),accent,fill_edge(.095,abs(surf),aa));
    }
    if (design==4) {
        vec2 leaf=abs(vec2(fract(x*2.)-.5,(y-.87)*2.));
        float clover=length(leaf-.116);
        return mix(mix(base,accent,fill_edge(.113,clover,aa)),cream,fill_edge(.066,length(leaf),aa));
    }
    if (design==5) {
        float k=abs(y-.82-clamp((x-.69)*.44,0.,.32));
        return mix(mix(base,cream,fill_edge(.15,k,aa)),accent,fill_edge(.093,k,aa));
    }
    if (design==6) {
        float slash=abs(fract((x-.67*y)*2.)-.5);
        vec3 tape=mix(accent,base,fill_edge(.14,slash,aa));
        return mix(mix(base,cream,fill_edge(.18,band,aa)),tape,fill_edge(.133,band,aa));
    }
    if (design==7) {
        float line=abs(abs(p.x)-.23);
        vec3 car=mix(base,accent,fill_edge(.166,line,aa));
        if (belt.z<.01) return mix(car,accent,fill_edge(.063,band,aa));
        vec2 disc=vec2(p.z-belt.y,y-.88)/belt.z;
        car=mix(car,accent,fill_edge(.233,length(disc),aa));
        float eight=abs(length(vec2(disc.x,abs(disc.y)-.066))-.067);
        return mix(car,navy,fill_edge(.022,eight,aa));
    }
    if (design==8) {
        float ridge=.68+abs(fract(x*.61)-.5)*.48;
        vec3 sky=mix(base,vec3(.95,.153,.09),fill_edge(1.04,y,aa));
        sky=mix(sky,accent,fill_edge(.212,length(vec2(fract(x*.61)-.5,y-1.0)),aa));
        return mix(sky,base,fill_edge(ridge,y,aa));
    }
    if (design==9) {
        vec2 tile=vec2(x*3.,y*5.);
        tile.x+=floor(tile.y)*.5;
        float arc=length(vec2(fract(tile.x)-.5,fract(tile.y)*.55));
        return mix(base,accent,fill_edge(.072,abs(arc-.5),aa)*fill_edge(.33,band,aa));
    }
    vec2 fish=vec2(fract(x*1.35)-.5,(y-.87)*1.35);
    float body=length(fish*vec2(.58,1.3));
    float tail=fill_edge(.0,fish.x+.22,aa)*fill_edge(.0,abs(fish.y)+fish.x+.22,aa)*step(-.38,fish.x);
    vec3 catch_of_day=mix(base,accent,max(tail,fill_edge(.165,body,aa)));
    return mix(catch_of_day,navy,fill_edge(.031,length(fish-vec2(.14,.024)),aa));
}

void vertex() {
    panel=VERTEX;
    stuff_at=VERTEX*stuff_scale;
    stuff_blend=stuff_weights(NORMAL);
    to_view=mat3(MODELVIEW_MATRIX);
}

void fragment() {
    vec3 col = COLOR.rgb;
    if (!preserve_trim) {
        col *= texture(coachwork, UV).rgb;
    }
    float value = peak(col);
    float original_value=peak(original.rgb);
    vec3 tint = original.rgb / original_value;
    vec3 hue = col / value;
    float delta = distance(tint,hue);
    float weight = 1.-smoothstep(.135,.36,delta);
    if (preserve_trim) {
        weight *= smoothstep(.085,.19,value);
    } else {
        weight *= smoothstep(.26,.58,value/original_value);
    }
    float lightness = .18+.825*value/max(original_value,.2);
    vec3 finish=paint.rgb;
    if (design>0) finish=signwriting(panel,finish);
    ALBEDO = mix(col, finish*min(lightness,1.26), weight)*stuff_tint();
    NORMAL=normalize(NORMAL+to_view*stuff_push()/max(length(to_view[1]),.0001));
    ROUGHNESS = mix(.8,.5,weight);
    SPECULAR = .45;
}
