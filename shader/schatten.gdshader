shader_type spatial;
render_mode cull_disabled, unshaded;
// Schattenform der Baeume: undurchsichtig, damit verdeckte Lagen nichts kosten. Im Bild selbst kommt sie nie vor.
global uniform vec4 wind_wert;     // xy Richtung*Staerke, z Zeit, w Boeen
#include "res://shader/wind.gdshaderinc"
void vertex(){vec3 o=wind_versatz((MODEL_MATRIX*vec4(VERTEX,1.0)).xyz,CUSTOM0);VERTEX+=(inverse(MODEL_MATRIX)*vec4(o,0.0)).xyz;}
void fragment(){ALBEDO=vec3(0.0);}
