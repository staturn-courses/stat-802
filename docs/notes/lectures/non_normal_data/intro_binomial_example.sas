/* Example I.1 - also used at beginning of Section IV  */
/* Binomial RCBD (paired-comparison) data              */
/* RCBD:  8 blocks, 2 treatments                       */
/* Response: Y ~ binomial(N=100,prob_trt)              */
/*     at each block*treatment combination             */  

data intro_binomial;
 input Block Treatment Y N;
 Pct=Y/N;
 ArcSinSqrtPct=arsin(sqrt(pct));
datalines;
1 0 98 100
1 1 94 100
2 0 95 100
2 1 36 100
3 0 93 100
3 1 85 100
4 0 94 100
4 1 88 100
5 0 99 100
5 1 91 100
6 0 61 100
6 1 82 100
7 0 84 100
7 1 43 100
8 0 92 100
8 1 71 100
;
/* pre-1990: ANOVA, normal approx to Binomial, Proc GLM */
proc glm data=intro_binomial;
 class Block Treatment;
 model Pct=Treatment Block;
 lsmeans Treatment / stderr;
run;
/* pre-1990: variance stabilizing transformation                       */
/* if you are enamored of transformations, this will shake your faith  */
proc glm data=intro_binomial;
 class Block Treatment;
 model ArcSinSqrtPct=Treatment Block;
 lsmeans Treatment / stderr;
 ods output LSMeans=lsm;
run;
/* Extra hustle: back transform the trt means and std errors   */
/*  so they are expressed as estimated probabilities           */
data asprob;
 set lsm;  
 Prob_Est=(sin(LSMean))**2;
 Std_Err_Prob_Est=2*(cos(LSMean))*stderr; /* using the Delta Rule */
proc print data=asprob;
 var Treatment Prob_Est Std_Err_Prob_Est;
run;
/* the GLMM - naively done                              */
/*   "naive" ==> fit same linear predictor as  
         Gaussian ANOVA to Binomial data                */
/* note note F-value vs. ANOVA                          */
/* for alpha < 0.05 worshippers: too good to be true?   */
/* in fact, yes, F-value is severly inflated            */
/* why? use WWFD ANOVA to understand                    */
proc glimmix data=intro_binomial;
class Block Treatment;
 model Y/N=Treatment;
 random intercept / subject=Block;
 lsmeans Treatment / ilink;
run;
/* the GLMM - correctly done - results reported in intro example, section I */
/* note in section IV we did some extra analyses focusing on overdispersion */
/* and conditional vs marginal models                                       */
/* these are shown below                                                    */
proc glimmix data=intro_binomial;
 class Block Treatment;
 model Y/N=Treatment;
 random intercept Treatment / subject=Block;
 lsmeans Treatment / ilink;
run;

/* 802 students!!! the following is extra background - not part of the class */
/* for those interested only                                                 */
/* stat majors: issues below covered in depth in STAT 971                    */

/* 1990's era - MIXED, random block effects, normal approx to binomial */
/* version 1: random block effects                                     */
proc mixed data=intro_binomial;
 class Block Treatment;
 model Pct=Treatment;
 random intercept / subject=Block;
 /* or, equivalently, random block;                                    */
 /* however, using "subject=..."  approach will adapt better 
    to large data sets and non-Gaussian response variables             */
 /* "subject=..."  form required for method=laplace or quadrature      */
 lsmeans Treatment;
run;
/* version 2: the Compound Symmetry equivalent                         */
proc mixed data=intro_binomial;
 class Block Treatment;
 model Pct=Treatment;
 repeated / subject=Block type=CS;
 lsmeans Treatment;
run;

/* post 2005 era: enter GLIMMIX                                        */
/* first approach - your MIXED instincts to GLIMMIX                    */ 
/* this model is direct analog to Proc MIXED with random blocks        */ 
/* version 1: uses GLIMMIX default (pseudo-likelihood method)          */
/* note implausibly large F-value for treatment effects                */ 
/*   this is the binomial version of overdispersion                    */
/* fully addressed in Section III of workshop with more discussion     */
/*   at the beginning of section IV                                    */
/* the problem here is that we are naively borrowing  
/*     the linear predictor from the Gaussian LMM                      */
/*   but there's more going on here                                    */
proc glimmix data=intro_binomial;
 class Block Treatment;
 model Y/N=Treatment;
 random intercept / subject=Block;
 lsmeans Treatment / ilink;
run; 
/* version 2: recommended - uses quadrature (or laplace)                 */
/* generalized chi-square from PL not a valid overdispersion diagnostic  */
/* conditional pearson chi-square/DF from quadrature or Laplace is valid */
/*  chi-sq/DF >> 1 ==> problem                                           */
proc glimmix data=intro_binomial method=quadrature;
 class Block Treatment;
 model Y/N=Treatment;
 random intercept / subject=Block;
 lsmeans Treatment / ilink;
run;

/* You MUST deal with overdispersion - if you don't, 
       type I error rate skyrockets                                    */                                      

/* ways to deal with over-dispersion - part I                          */
/*                                                                     */
/* the "Classic": insert a scale (overdispersion) parameter            */
/* anytime you have "random _residual_" you MUST use the default
    pseudo-likelihood estimation method                                */
/* model-based or empirical (sandwich) std error estimates possible    */
/* empirical has bias-correction (MBN)                                 */
/* jury is out on which to use                                         */
proc glimmix data=intro_binomial /*empirical*/ /*=mbn*/;
 class Block Treatment;
 model Y/N=Treatment;
 random intercept / subject=Block;
 random _residual_;
 lsmeans Treatment / ilink;
run;
/* simulation work to date suggests the "classic" approach is
    ineffective in controlling type I error                            */ 

/* ways to deal with over-dispersion - part II                         */
/*                                                                     */
/* GEE-type model                                                      */
/* you can run this with GENMOD, too                                   */
/* note estimated means (data scale) IDENTICAL to normal approx ANOVA  */
proc glimmix data=intro_binomial /*empirical*/ /*=mbn*/;
 class Block Treatment;
 model Y/N=Treatment;
 random _residual_ / subject=Block type=CS;
 lsmeans Treatment / ilink;
run;
/* note: GEE also use linear scale (overdispersion) parameter          */
/* it just replaces random block variance with CS parameter            */
/* ==> no reason to believe GEE is any more effective in 
    controlling type I error than the "classic" approach               */
/* at least not here in this example                                   */ 

/* ways to deal with over-dispersion - part III                        */
/*                                                                     */
/* "What would Fisher do?" process                                     */
/* write the skeleton ANOVA & pay attention to what it tells you       */
/*  => specifically, Block*Treatment is a source of variation, too     */

/* so now we run a "true GLMM"                                         */
/* note - we can use quadrature or Laplace now                         */
/*   because there is no "random _residual_" statement                 */
/* also note random block*treatment and random _residual_ scale terms
    are not identifiable, so a model with both would be nonsense       */

/* this result differs from GLMM preseted in workshop slightly         */
/* it uses method=laplace to obtain pearson chi-sq/DF                  */
/*   to show that the overdispersion issue has been resolved           */
proc glimmix data=intro_binomial method=laplace;
 class Block Treatment;
 model Y/N=Treatment;
 random intercept Treatment / subject=Block;
 lsmeans Treatment / ilink;
run;

/* ways to deal with over-dispersion - part IV                         */
/*                                                                     */
/* Block*Treatment is a source of variation ==>  
    binomial prob is perturbed at unit-of-observation level            */
/* GLIMMIX assumes this perturbation to be Gaussian                    */
/* It may be non-normal (e.g. Beta)                                    */
/* However, experience shows GLIMMIX works quite well anyway           */ 


/* NOW
    if you simulate data using a probability process that could
    plausibly give rise to binomial data in a randomized complete block design
   and compare these models in terms of 
     - type I error control
     - power when the Prob_Trt actually differ for the two treatments
     - accuracy of estimates of Prob_Trt
     - accuracy of std errors in estimating the std deviation of the sampling distribution
 you will find that 
   the methods normal approx, arc sine transform, and the last GLMM (overdispersion alternative III) 
        control type I error equally well; the GEE and GLMM+scale parameter (overdispersion alternatives I and II)
        aren't quite as good (but close) 
  however, there are criteria other than type I error control - for these 
  the last GLMM (overdispersion alternative III) outperforms all of the alternatives by a wide margin 
     on the other 3 criteria
   for power and accuracy of Prob_Trt, differences among the  normal approximation to the binomial 
        (either the fixed block GLM or random block MIXED version),
      the GEE and the GLIMMIX random-block-plus-overdispersion scale parameter 
      are negligible, 
   for the 4th criterion (accuracy of std errors), where the normal approx
         assumes homogeneous variance it - predictably - is miserably inaccurate  
   the arc-sin square root transform does a bit better than the GEE/GLMM-scale (overdispersion alternatives I and II)
      but is nowhere close to the the last GLMM (overdispersion alternative III)
   if we put overall performance on a Lickert scale and place 
     the normal approximation at 0 and the last GLMM at 10, the GEE is about 2 and the arc-sine-sqrt is about 3.
*/
   
