function P=case_setup(P,kind,policy,offset,yaw)
P.mode=6;P.frac=~strcmp(policy,'off');if strcmp(policy,'guard'),P.mode=8;end
P.e=offset;P.psi=deg2rad(yaw);
switch kind
 case 'full'
 case 'old'
    P.sections=1;P.swing=0;P.muStatic=.15;P.step=.0005;
 case 'base'
    P.sections=1;P.swing=0;P.muStatic=.15;
 case 'swing'
    P.sections=1;P.muStatic=.15;
 case 'friction'
    P.sections=1;
 case 'noSwing'
    P.swing=0;
 case 'constant'
    P.muStatic=.15;
 case 'muLow'
    P.muStatic=.15;P.muHook=.12;
 case 'muHigh'
    P.muStatic=.21;P.muHook=.18;
 case 'slowDecay'
    P.vS=2*P.vS/.5;
 case 'soft'
    P.Khook=P.Khook*.5;
 case 'stiff'
    P.Khook=P.Khook*2;
 case 'light'
    P.rhoLine=P.rhoLine*.5;
 case 'heavy'
    P.rhoLine=P.rhoLine*2;
 case 'equalEA'
    P.kLaw=1;
 case 'fine'
    P.step=.0000625;
 case 'coarse2'
    P.sections=2;
 case 'mesh8'
    P.sections=8;P.step=.00004;
 case 'mesh8fine'
    P.sections=8;P.step=.00002;
 case 'noFriction'
    P.muHook=0;P.muStatic=0;
 otherwise,error('Unknown variant');
end
end
