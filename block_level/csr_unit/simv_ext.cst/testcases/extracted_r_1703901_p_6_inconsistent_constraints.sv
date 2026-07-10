class c_1703901_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h13;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703901_6;
    c_1703901_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xz00000x10z0z010z001xxz1x1zx00x0zzzzzzxxzxzxzxxzzxxxzxzxzzzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
