shader_type spatial;
render_mode cull_disabled, depth_prepass_alpha, diffuse_lambert, specular_schlick_ggx;
#define HAAR
#include "res://shader/figur_kern.gdshaderinc"
