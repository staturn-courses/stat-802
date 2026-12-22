options ps=64 ls=100;
data calf;
input calf trt t2 t4 t6 t8 t10;
datalines;
1 1 245 271 287 287  293
2 1 260 290 300 313  321
3 1 245 285 298 319  334
4 1 268 308 309 324  336
5 1 239 282 299 321  332
6 1 242 263 277 299  308
7 1 246 279 292 299  300
8 1 270 302 321 334  337
9 1 243 272 276 289  300
10 1 247 275 286 302 319
1 2 230 259 266 292  290
2 2 258 277 293 323 340
3 2 248 297 313 340 365
4 2 253 292 310 333 353
5 2 262 300 314 331 348
6 2 237 271 288 316 333
7 2 239 268 290 313 318
8 2 255 293 307 336 344
9 2 234 256 266 300 293
10 2 259 294 313 247 362
;
data calf2;
set calf;
time=1; weight=t2; output;
time=2; weight=t4; output;
time=3; weight=t6; output;
time=4; weight=t8; output;
time=5; weight=t10; output;
keep calf trt time weight;
run;
proc print data=calf2;
run;
proc glimmix data=calf2;
class calf trt time;
model weight=trt time trt*time/ddfm=satterth;
random calf(trt);
title 'Split Plot in Time';
run;
proc glimmix data=calf2;
class calf trt time;
model weight=trt time trt*time/ddfm=kr ;
random _residual_/type=cs subject=calf(trt);
title 'Compound Symmetry';
run;
proc glimmix data=calf2;
class calf trt time;
model weight=trt time trt*time/ddfm=kr;
random _residual_/type=un subject=calf(trt);
title 'Unstructured';
run;
proc glimmix data=calf2;
class calf trt time;
model weight=trt time trt*time/ddfm=kr;
random _residual_/type=ar(1) subject=calf(trt);
title 'AR(1)';
run;
proc glimmix data=calf2;
class calf trt time;
model weight=trt time trt*time/ddfm=kr;
random _residual_/type=toep subject=calf(trt);
title 'Toeplitz';
run;
proc glimmix data=calf2;
class calf trt time;
model weight=trt time trt*time/ddfm=kr;
random _residual_/type=ante(1) subject=calf(trt);
title 'Ante(1)';
run;
