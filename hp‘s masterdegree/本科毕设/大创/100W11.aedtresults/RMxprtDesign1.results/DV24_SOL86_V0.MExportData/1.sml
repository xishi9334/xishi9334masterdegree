// BEGIN ANSOFT HEADER
//         Left: A X
//        Right: ROT1 ROT2 Pos

// A           : DC plus
// X           : DC minus
// ROT1        : Mechanical plus
// ROT2        : Mechanical minus
// Pos         : Position
// END ANSOFT HEADER

MODELDEF Setup1
{
PORT electrical: A;
PORT electrical: X;
PORT ROTATIONAL_V: ROT1;
PORT ROTATIONAL_V: ROT2;
PORT REAL OUT ANGLE[deg]: Pos = VM_Pos.V;
PORT REAL IN ANGLE[deg]: IniPos = 0;

INTERN  EV       Speed  N1:=NM_1, N2:=GND  ( QUANT:=Torq.V, FACT:=1 ); 
INTERN  II       Torq  N1:=NM_6, N2:=NM_5  ( QUANT:=Speed.I, FACT:=1 ); 
UMODEL D2D D2D1 N1:=NM_5, N2:=ROT1 ( NATURE_1:="electrical", NATURE_2:="Rotational_V" ) SRC: DLL( File:="Domains.dll");
UMODEL D2D D2D2 N1:=NM_6, N2:=ROT2 ( NATURE_1:="electrical", NATURE_2:="Rotational_V" ) SRC: DLL( File:="Domains.dll");
INTERN  VM       VM_Pos  N1:=NM_2, N2:=GND  ; 
MODEL Setup1_phase model1 N_1:=A, N_2:=X, N_3:=NM_1, N_4:=NM_2 ( pos0:=IniPos );


// BEGIN ANSOFT HEADER
//         Left: N_1 N_2
//        Right: N_3 N_4
// END ANSOFT HEADER

MODELDEF Setup1_phase
{
PORT electrical: N_3;
PORT electrical: N_1;
PORT electrical: N_4;
PORT electrical: N_2;
PORT REAL IN: pos0 = 0;

INTERN  AM       Ia  N1:=N_5, N2:=N_6  ; 
INTERN  R        R1  N1:=N_6, N2:=N_7  ( R:=0.153855 ); 
INTERN  L        L1  N1:=N_7, N2:=N_8  ( L:=9.09632e-05, I0:=0 ); 
INTERN  EV       Em  N1:=N_8, N2:=N_2  ( QUANT:=VM_Speed.V, FACT:=-0.0381295 ); 
INTERN  II       Tm  N1:=GND, N2:=N_3  ( QUANT:=Ia.I, FACT:=0.0381295 ); 
INTERN  VM       VM_Speed  N1:=N_3, N2:=GND  ; 
INTERN  IV       Gx  N1:=GND, N2:=N_9  ( QUANT:=VM_Speed.V, FACT:=1 ); 
INTERN  C        Cx  N1:=N_9, N2:=GND  ( C:=1, V0:=pos0*0.0174533 ); 
INTERN  VM       VM_Pos  N1:=N_9, N2:=GND  ; 
INTERN  EV       Ex  N1:=GND, N2:=N_4  ( QUANT:=VM_Pos.V, FACT:=57.2958 ); 

UMODEL  SpiceLibrary  Dbrush_D1  N1:=N_1, N2:=N_5   ( PLINE:="DIODE,IS=1E-014,N=1.55549," ) SRC: DLL( FILE:=SpiceLibrary.dll );
UMODEL  SpiceLibrary  Dbrush_D2  N1:=N_5, N2:=N_1   ( PLINE:="DIODE,IS=1E-014,N=1.55549," ) SRC: DLL( FILE:=SpiceLibrary.dll );
}

}
