class c_1701367_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1d;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701367_6;
    c_1701367_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zzxx11010x0z0xx1zz1xxz1100z10zz1zzxxzxzxxxzxzzzxxxxxxxxzxzzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
